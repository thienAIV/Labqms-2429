-- Per-criterion evidence quotas and mandatory-level display for all 12 chapters / 169 criteria.
begin;

-- Every materialized criterion has one document and one record requirement. Keep existing expert-defined rows.
insert into public.evidence_requirements(criterion_id,evidence_type_id,title,description,mandatory,minimum_items,requires_signature,requires_approval,verification_status,source_url)
select c.id,et.id,
 case et.category when 'controlled_document' then 'Tài liệu bắt buộc của tiêu chí '||c.code else 'Hồ sơ bắt buộc của tiêu chí '||c.code end,
 'Danh mục bằng chứng mặc định để quản trị viên cấu hình theo phạm vi thực tế. Số lượng không được hiểu là nguyên văn của Quyết định 2429/QĐ-BYT nếu chưa được xác minh.',
 true,1,false,true,'unverified',coalesce(c.source_url,'PDF QD-2429-QD-BYT-2017.pdf')
from public.criteria c cross join public.evidence_types et
where et.category in('controlled_document','quality_record')
and not exists(select 1 from public.evidence_requirements r where r.criterion_id=c.id and r.evidence_type_id=et.id);

-- Worked configuration requested for 3.1: 5 documents and 6 records. Admin may later change these values.
update public.evidence_requirements r set mandatory=true,minimum_items=case et.category when 'controlled_document' then 5 else 6 end
from public.criteria c,public.evidence_types et
where r.criterion_id=c.id and r.evidence_type_id=et.id and c.code='3.1' and et.category in('controlled_document','quality_record');

create or replace function public.admin_set_evidence_quota(target_requirement uuid,target_minimum integer,target_mandatory boolean default true)
returns void language plpgsql security definer set search_path=public as $$
begin
 if not public.is_lab_admin() then raise exception 'LAB_ADMIN_REQUIRED'; end if;
 if target_minimum<0 or target_minimum>100 then raise exception 'MINIMUM_OUT_OF_RANGE_0_100'; end if;
 update public.evidence_requirements set minimum_items=target_minimum,mandatory=target_mandatory where id=target_requirement;
 if not found then raise exception 'REQUIREMENT_NOT_FOUND'; end if;
end$$;
revoke all on function public.admin_set_evidence_quota(uuid,integer,boolean) from public;
grant execute on function public.admin_set_evidence_quota(uuid,integer,boolean) to authenticated;

create or replace view public.evidence_matrix with (security_invoker=true) as
select ch.id chapter_id,ch.roman,c.id criterion_id,c.code criterion_code,c.legal_text,c.max_score,
 r.id requirement_id,r.title requirement_title,et.category evidence_category,r.mandatory,r.frequency,
 count(e.id) evidence_uploaded,
 count(e.id) filter(where e.status='approved' and(e.valid_until is null or e.valid_until>=current_date)) evidence_valid,
 case when count(e.id) filter(where e.status='approved' and(e.valid_until is null or e.valid_until>=current_date))>=r.minimum_items then 'Đủ bằng chứng hợp lệ'
      when count(e.id)=0 then 'Chưa có bằng chứng' when count(e.id) filter(where e.status in('rejected','expired','withdrawn'))>0 then 'Có bằng chứng nhưng không hợp lệ' else 'Cần bổ sung' end completeness_status,
 c.mandatory_level,r.description requirement_description,r.minimum_items,r.verification_status requirement_verification_status,
 greatest(r.minimum_items-count(e.id) filter(where e.status='approved' and(e.valid_until is null or e.valid_until>=current_date)),0) evidence_missing
from public.evidence_requirements r join public.criteria c on c.id=r.criterion_id join public.chapters ch on ch.id=c.chapter_id join public.evidence_types et on et.id=r.evidence_type_id left join public.evidence_items e on e.requirement_id=r.id and e.deleted_at is null
group by ch.id,ch.roman,c.id,c.code,c.legal_text,c.max_score,r.id,r.title,r.description,et.category,r.mandatory,r.minimum_items,r.frequency,r.verification_status,c.mandatory_level;
grant select on public.evidence_matrix to authenticated;
commit;
