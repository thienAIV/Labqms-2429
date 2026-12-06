begin;
insert into public.criterion_guidance(criterion_id,requirement_summary,implementation_steps,assessor_checks,common_gaps,source_document,source_url,source_page,verification_status)
select c.id,c.legal_text,
 jsonb_build_array('Đọc nguyên văn tiêu chí và xác định phạm vi, người phụ trách.','Ban hành tài liệu được phê duyệt và kiểm soát phiên bản phù hợp yêu cầu.','Phổ biến, đào tạo và triển khai tại các vị trí liên quan.','Lưu hồ sơ chứng minh thực hiện trong kỳ đánh giá.','Tự kiểm tra, xử lý thiếu sót và rà soát hiệu lực định kỳ.'),
 '["Đáp ứng đúng nguyên văn tiêu chí","Tài liệu hiện hành có phê duyệt","Có hồ sơ triển khai thực tế","Tài liệu, phỏng vấn và quan sát nhất quán","Có theo dõi và xử lý thiếu sót"]'::jsonb,
 '["Có tài liệu nhưng không có hồ sơ","Thiếu phê duyệt hoặc dùng bản hết hiệu lực","Hồ sơ thiếu ngày/chữ ký","Thực tế không phù hợp tài liệu","Không chứng minh được việc rà soát"]'::jsonb,
 'Quyết định 2429/QĐ-BYT ngày 12/06/2017','https://files.thuvienphapluat.vn/uploads/FilePDFUpload/351985.pdf',coalesce(c.source_page,1),'in_review'
from public.criteria c
on conflict(criterion_id) do update set requirement_summary=excluded.requirement_summary,source_document=excluded.source_document,source_url=excluded.source_url,source_page=excluded.source_page,updated_at=now();
with g as(select g.id guidance_id,c.code,c.legal_text from public.criterion_guidance g join public.criteria c on c.id=g.criterion_id),x as(
select g.*,v.kind,v.title,v.description,v.ord from g cross join lateral(values
('controlled_document','Tài liệu/quy trình tiêu chí '||g.code,'Tài liệu được phê duyệt mô tả cách đáp ứng: '||left(g.legal_text,180),1),
('controlled_document','Hướng dẫn và biểu mẫu tiêu chí '||g.code,'Hướng dẫn công việc và biểu mẫu kiểm soát dùng để triển khai.',2),
('quality_record','Hồ sơ thực hiện tiêu chí '||g.code,'Hồ sơ đã hoàn thành chứng minh yêu cầu được thực hiện.',3),
('quality_record','Hồ sơ rà soát tiêu chí '||g.code,'Biên bản, checklist, báo cáo hoặc nhật ký giám sát và xử lý thiếu sót.',4)
)v(kind,title,description,ord))
insert into public.criterion_guidance_evidence(guidance_id,evidence_kind,title,description,required,sort_order)
select guidance_id,kind,title,description,true,ord from x where not exists(select 1 from public.criterion_guidance_evidence e where e.guidance_id=x.guidance_id and e.title=x.title);
commit;
