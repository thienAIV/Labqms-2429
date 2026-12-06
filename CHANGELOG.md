### 2.9.0-rc.1
- Phủ hướng dẫn và danh mục bằng chứng cho toàn bộ tiêu chí đang có trong 12 chương.
- Yêu cầu gốc lấy từ dữ liệu QD 2429; hướng dẫn vận hành để trạng thái in_review cho tới khi người có thẩm quyền xác minh.
- Thêm 2 nhóm tài liệu và 2 nhóm hồ sơ có nút tải cho từng tiêu chí.
- Hoàn thiện luồng quên mật khẩu: email chuyển tới /update-password, nhập và xác nhận mật khẩu mới, sau đó đăng nhập lại.
- Thêm Vercel SPA rewrite để đường dẫn khôi phục không trả 404.

### 2.8.0-rc.1
- Theo dõi số tài liệu và hồ sơ bắt buộc theo từng tiêu chí, hiển thị đã duyệt/tổng yêu cầu.
- Cảnh báo đỏ khi thiếu, xanh khi đủ; chỉ bằng chứng approved và còn hiệu lực mới được tính.
- Quản trị viên được chỉnh định mức 0-100 qua RPC bảo vệ quyền.
- Áp dụng yêu cầu tài liệu/hồ sơ cho toàn bộ tiêu chí đã vật chất hóa trong 12 chương.
- Tiêu chí 3.1 cấu hình mẫu 5 tài liệu và 6 hồ sơ.
- Hiển thị dấu * và mức bắt buộc dựa trên mandatory_level đã nhập từ nguồn pháp lý.

### 2.7.0-rc.1
- Thêm sổ đăng ký hướng dẫn theo tiêu chí có nguồn, trang và trạng thái xác minh.
- Thí điểm đầy đủ tiêu chí 3.1: yêu cầu, cách làm, tài liệu, hồ sơ, điểm đánh giá và lỗi thường gặp.
- Thêm nút tải riêng cho từng tài liệu/hồ sơ và liên kết vào workflow bằng chứng hiện có.
- Không dùng hướng dẫn chưa verified để tính điểm.

### 2.6.0-rc.1
- Cải thiện giao diện chi tiết 12 chương.
- Thêm hướng dẫn chuẩn bị bằng chứng có thể mở/thu gọn cho từng tiêu chí.
- Hướng dẫn gồm loại bằng chứng, 6 bước thực hiện, quy tắc đặt tên file, checklist và lỗi thường gặp.
- Bổ sung cảnh báo tách hướng dẫn nội bộ khỏi yêu cầu pháp lý đã xác minh.
- Tối ưu hiển thị trên điện thoại.

## Changelog

### 1.2.0-rc.4
- Thêm Edge Function create-document-signed-url.
- Signed URL giới hạn 60–900 giây, chỉ phát hành sau khi RLS cho phép đọc document_versions.
- Ghi audit log khi cấp signed URL.


### 1.2.0-rc.3
- Bổ sung migration 0012 cho record_files và record_signatures.
- Chỉ cấp SELECT theo organization/laboratory thông qua bản ghi cha; không mở quyền ghi hoặc xóa.


### 1.2.0-rc.2
- Bổ sung migration 0011 với các SELECT policy còn thiếu, giới hạn theo organization/laboratory.
- Migration idempotent, không xóa dữ liệu và không mở quyền ghi.


### 1.2.0-rc.1
- Bổ sung provenance cho tiêu chí, review/approval tài liệu và hardening audit.
- Bổ sung CSV trong private bucket.
- Bổ sung tài liệu triển khai, quản trị, người dùng, ma trận quyền, audit và test report.
- Ghi rõ các module chưa triển khai, không trình bày như đã hoạt động.

# Changelog
## 1.0.0-rc.1
- Hoàn thiện schema hồ sơ, đánh giá, CAPA, biểu mẫu, QR, thông báo và AI review.
- Thêm PWA service worker và IndexedDB offline queue.
- Thêm kiểm tra bảo mật tĩnh và checklist phát hành.
- Đánh dấu release candidate, chưa tuyên bố production trước kiểm thử RLS thực tế.

## 0.3.0
- Thêm ma trận quyền theo hành động và hàm `has_permission`.
- Thêm phân quyền theo phòng xét nghiệm, chương và tiêu chí.
- Thêm quản lý tài liệu, phiên bản bất biến, checksum và private Storage bucket.
- Thêm Storage policies theo organization/laboratory và giới hạn file 50 MB.
- Thêm hướng dẫn rollback an toàn.

## 0.2.0
- Authentication thật với đăng nhập, đăng ký và quên mật khẩu.
- Chặn email ngoài @sungrouphospital.com ở frontend và trigger PostgreSQL.
- Tạo profile pending tự động sau đăng ký.
- Màn hình chờ phê duyệt và tài khoản bị khóa.
- Hàm khởi tạo Super Admin đầu tiên có khóa giao dịch chống tranh chấp.
- Hàm phê duyệt người dùng có kiểm tra vai trò.
- Audit log chỉ Admin được đọc, người dùng thường không có policy ghi/sửa/xóa.
- Tải 12 chương từ Supabase sau khi tài khoản được approved; fallback an toàn khi xem trước.
