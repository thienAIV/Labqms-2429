-- Source-grounded implementation guidance. Guidance is operational advice, not legal text and never awards points.
begin;
create table if not exists public.criterion_guidance(
 id uuid primary key default gen_random_uuid(), criterion_id uuid not null unique references public.criteria(id) on delete cascade,
 requirement_summary text not null, implementation_steps jsonb not null default '[]'::jsonb,
 assessor_checks jsonb not null default '[]'::jsonb, common_gaps jsonb not null default '[]'::jsonb,
 source_document text not null, source_url text not null, source_page integer not null check(source_page>0),
 verification_status text not null default 'draft' check(verification_status in('draft','in_review','verified','retired')),
 verified_by uuid references public.profiles(id), verified_at timestamptz, updated_at timestamptz not null default now(),
 check(verification_status<>'verified' or (verified_by is not null and verified_at is not null))
);
create table if not exists public.criterion_guidance_evidence(
 id uuid primary key default gen_random_uuid(), guidance_id uuid not null references public.criterion_guidance(id) on delete cascade,
 evidence_kind text not null check(evidence_kind in('controlled_document','quality_record')),
 title text not null, description text not null, required boolean not null default true, sort_order integer not null default 0
);
alter table public.criterion_guidance enable row level security;
alter table public.criterion_guidance_evidence enable row level security;
do $$ begin
 if not exists(select 1 from pg_policies where schemaname='public' and tablename='criterion_guidance' and policyname='criterion_guidance_read') then
  create policy criterion_guidance_read on public.criterion_guidance for select to authenticated using(public.is_approved_user());
 end if;
 if not exists(select 1 from pg_policies where schemaname='public' and tablename='criterion_guidance_evidence' and policyname='criterion_guidance_evidence_read') then
  create policy criterion_guidance_evidence_read on public.criterion_guidance_evidence for select to authenticated using(exists(select 1 from public.criterion_guidance g where g.id=criterion_guidance_evidence.guidance_id));
 end if;
end $$;
grant select on public.criterion_guidance,public.criterion_guidance_evidence to authenticated;
-- 3.1: exact criterion requirement is sourced from QD 2429, PDF page 17. Guidance remains draft until an authorized reviewer verifies it in production.
insert into public.criterion_guidance(criterion_id,requirement_summary,implementation_steps,assessor_checks,common_gaps,source_document,source_url,source_page,verification_status)
select c.id,
 'PXN xây dựng yêu cầu về trình độ chuyên môn, bằng cấp, đào tạo, kinh nghiệm và các kỹ năng cần thiết cho từng vị trí trong PXN.',
 '["Lập danh mục toàn bộ vị trí công việc trong PXN.","Xác định cho từng vị trí: trình độ chuyên môn, văn bằng/chứng chỉ, đào tạo bắt buộc, kinh nghiệm và kỹ năng.","Đối chiếu yêu cầu với phạm vi kỹ thuật và nhiệm vụ thực tế.","Phê duyệt ma trận yêu cầu năng lực và ban hành có kiểm soát.","Đối chiếu từng nhân viên với yêu cầu vị trí; lập kế hoạch bù khoảng trống năng lực.","Rà soát khi thay đổi kỹ thuật, thiết bị, nhân sự hoặc tối thiểu hằng năm."]'::jsonb,
 '["Có đủ yêu cầu năng lực cho tất cả vị trí","Yêu cầu phù hợp phạm vi xét nghiệm thực tế","Tài liệu có mã, phiên bản, ngày hiệu lực và phê duyệt","Có bằng chứng đối chiếu từng nhân viên với vị trí","Khoảng trống năng lực có kế hoạch xử lý"]'::jsonb,
 '["Chỉ có mô tả công việc nhưng không quy định tiêu chuẩn năng lực","Yêu cầu chung cho mọi vị trí, không phân biệt kỹ thuật","Không cập nhật khi bổ sung xét nghiệm hoặc thiết bị","Không có hồ sơ đối chiếu năng lực nhân viên"]'::jsonb,
 'Quyết định 2429/QĐ-BYT ngày 12/06/2017','PDF QD-2429-QD-BYT-2017.pdf',17,'draft'
from public.criteria c where c.code='3.1'
on conflict(criterion_id) do update set requirement_summary=excluded.requirement_summary,implementation_steps=excluded.implementation_steps,assessor_checks=excluded.assessor_checks,common_gaps=excluded.common_gaps,source_document=excluded.source_document,source_url=excluded.source_url,source_page=excluded.source_page,updated_at=now();
with g as(select g.id from public.criterion_guidance g join public.criteria c on c.id=g.criterion_id where c.code='3.1')
insert into public.criterion_guidance_evidence(guidance_id,evidence_kind,title,description,required,sort_order)
select g.id,x.kind,x.title,x.description,true,x.ord from g cross join(values
 ('controlled_document','Ma trận yêu cầu năng lực theo vị trí','Quy định trình độ, bằng cấp, đào tạo, kinh nghiệm và kỹ năng cho từng vị trí.',1),
 ('controlled_document','Bản mô tả công việc','Mô tả trách nhiệm, quyền hạn, nhiệm vụ và tiêu chuẩn của từng chức danh.',2),
 ('quality_record','Hồ sơ văn bằng và chứng chỉ','Bản sao văn bằng, chứng chỉ hành nghề/chứng nhận đào tạo liên quan của từng nhân viên.',3),
 ('quality_record','Phiếu đánh giá khoảng trống năng lực','Đối chiếu năng lực hiện có với yêu cầu vị trí và kế hoạch bổ sung.',4),
 ('quality_record','Biên bản rà soát định kỳ','Bằng chứng đã rà soát và cập nhật yêu cầu năng lực khi có thay đổi.',5)
) as x(kind,title,description,ord)
where not exists(select 1 from public.criterion_guidance_evidence e where e.guidance_id=g.id and e.title=x.title);
commit;
