# Cân bằng chuyền sản xuất (Line Balancing) và cải thiện công thái học

> **Nhóm chuyên môn:** Sản xuất, Chất lượng, ISO & An toàn | **Kho độc lập:** `vbc-official/mfg-ergonomics-line-balancing` | **Giấy phép:** MIT

Đo thời gian thao tác (Time Study), tính Takt Time và cân bằng tải giữa các trạm trên chuyền sản xuất để xóa bỏ nút thắt cổ chai, kết hợp cải thiện công thái học (Ergonomics) giúp giảm mệt mỏi và chấn thương cho công nhân.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Cân bằng chuyền sản xuất (Line Balancing) và cải thiện công thái học** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Trên chuyền có người làm không kịp việc (tạo đống bán thành phẩm ùn ứ trước mặt) trong khi người ở trạm kế tiếp lại ngồi chơi chờ hàng.
- Năng suất chuyền thực tế thấp hơn nhiều so với công suất lý thuyết hoặc đơn hàng tăng đột biến cần sắp xếp lại số lượng công nhân trên chuyền.
- Công nhân thường xuyên than phiền đau lưng, mỏi cổ tay, mỏi vai gáy do phải cúi gập người, với tay quá xa hoặc nâng vật nặng sai tư thế.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `mfg-ergonomics-line-balancing` để thực hiện: Cân bằng chuyền sản xuất (Line Balancing) và cải thiện công thái học."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Cân bằng chuyền sản xuất (Line Balancing) và cải thiện công thái học."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Cân bằng chuyền sản xuất (Line Balancing) và cải thiện công thái học."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Kỹ thuật Công nghiệp (IE - Industrial Engineering): Đo thời gian thao tác (Time Study), Biểu đồ cân bằng chuyền (Yamazumi Chart) và Takt Time.
- Tiêu chuẩn Công thái học NIOSH (National Institute for Occupational Safety and Health) và công cụ đánh giá tư thế RULA / REBA.
- Nguyên tắc bố trí vùng làm việc (Strike Zone / Golden Zone) trong thiết kế trạm thao tác Lean.

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Nhu cầu sản lượng và thời gian ca** | Số lượng sản phẩm cần hoàn thành trong ngày/ca và tổng số phút làm việc thực tế khả dụng mỗi ca. |
| **Danh sách công đoạn trên chuyền** | Thứ tự các bước lắp ráp/gia công, số lượng công nhân hiện tại ở mỗi trạm và yêu cầu kỹ năng đặc thù. |
| **Dữ liệu đo thời gian (Time Study)** | Thời gian hoàn thành thực tế của từng công đoạn (đo lặp lại tối thiểu 5-10 chu kỳ cho mỗi trạm). |
| **Điều kiện thể chất tại trạm** | Chiều cao bàn làm việc, ghế ngồi, trọng lượng vật nâng, tần suất lặp lại thao tác và độ chiếu sáng. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Nhu cầu sản lượng và thời gian ca": "<Số lượng sản phẩm cần hoàn thành trong ngày/ca v>",
  "Danh sách công đoạn trên chuyền": "<Thứ tự các bước lắp ráp/gia công, số lượng công >",
  "Dữ liệu đo thời gian (Time Study)": "<Thời gian hoàn thành thực tế của từng công đoạn >",
  "Điều kiện thể chất tại trạm": "<Chiều cao bàn làm việc, ghế ngồi, trọng lượng vậ>"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Tính Takt Time dựa trên nhu cầu khách hàng
  - Xác định Thời gian sản xuất khả dụng trong ca (Available Time - đã trừ thời gian nghỉ giải lao, họp đầu ca, 5S cuối ca).
  - Chia Thời gian khả dụng cho Sản lượng mục tiêu để ra Takt Time (nhịp độ yêu cầu: cứ bao nhiêu giây phải ra 1 sản phẩm).

### Bước 2: Đo thời gian thực tế (Time Study) và vẽ Biểu đồ Yamazumi
  - Bấm giờ từng công đoạn nhỏ trên chuyền (bằng đồng hồ bấm giây hoặc quay video) qua nhiều chu kỳ, loại bỏ các giá trị bất thường và tách riêng thời gian Gia tăng giá trị (VA) với Không gia tăng giá trị (NVA).
  - Vẽ biểu đồ cột chồng Yamazumi cho tất cả các trạm làm việc kèm đường ngang Takt Time để nhìn rõ trạm nào vượt quá Takt Time (Nút thắt - Bottleneck) và trạm nào bị non tải.

### Bước 3: Tái phân bổ thao tác để Cân bằng chuyền (Line Balancing)
  - Áp dụng ECRS (Eliminate - Combine - Rearrange - Simplify): loại bỏ thao tác thừa trước, sau đó chuyển bớt các bước nhỏ từ trạm quá tải sang trạm non tải lân cận.
  - Nếu có 1 trạm không thể chia nhỏ hơn Takt Time, cân nhắc bố trí 2 người/2 máy chạy song song cho riêng trạm đó, hoặc cải tiến đồ gá để rút ngắn Cycle Time.

### Bước 4: Đánh giá và cải thiện Công thái học (Ergonomics) tại trạm
  - Kiểm tra vùng với tay và chiều cao bàn thao tác: giữ vật tư thường dùng trong vùng với tay tự nhiên (khoảng 35-45cm trước mặt), tránh để công nhân phải vặn xoắn cột sống hoặc nâng tay quá vai.
  - Bổ sung thảm chống mỏi cho vị trí đứng lâu, điều chỉnh độ cao ghế/bàn phù hợp (khuỷu tay ngang mặt bàn), sử dụng xe nâng thủy lực hoặc con lăn trượt cho kiện hàng nặng.

### Bước 5: Chạy thử nghiệm bố cục mới và theo dõi hiệu suất cân bằng
  - Thử nghiệm sơ đồ chuyền mới trên thực tế, đào tạo công nhân đa năng (Cross-training) ở các trạm mới ghép.
  - Tính lại Chỉ số cân bằng chuyền (Line Balancing Efficiency %) và theo dõi sản lượng thực tế sau 1 tuần ổn định.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Takt Time = Thời gian làm việc khả dụng trong ca (giây) / Sản lượng mục tiêu trong ca (sản phẩm).
- Số lượng nhân công lý thuyết tối thiểu = Tổng thời gian thao tác tất cả công đoạn (Sum of Cycle Times) / Takt Time.
- Hiệu suất cân bằng chuyền (Line Balancing Efficiency %) = [Tổng thời gian thao tác / (Số trạm thực tế x Thời gian chu kỳ của trạm lâu nhất)] x 100% (Mục tiêu >= 85%).
- Giới hạn nâng hạ thủ công an toàn (theo khuyến cáo công thái học cơ bản): Tránh nâng vật > 20-23kg liên tục một mình mà không có thiết bị hỗ trợ.

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Bấm giờ dựa trên công nhân làm nhanh nhất trong điều kiện hoàn hảo rồi áp làm định mức chung, khiến chuyền mới chạy thực tế bị hụt hơi ngay.
- [!] Chỉ tập trung chia lại việc để giảm Cycle Time mà bắt công nhân phải đứng vặn người hoặc với tay quá xa, gây đau mỏi và giảm năng suất vào cuối ca.
- [!] Gộp các bước việc từ 2 trạm cách xa nhau trên mặt bằng khiến công nhân phải đi bộ qua lại nhiều hơn.

### Checklist đầu ra bắt buộc
- [ ] Bảng tính Takt Time và Bảng đo thời gian thao tác (Time Study Sheet) chi tiết từng bước.
- [ ] Biểu đồ Yamazumi Trước và Sau khi cân bằng chuyền kèm chỉ số Line Balancing Efficiency %.
- [ ] Checklist đánh giá Công thái học (Ergonomics Audit) tại từng trạm làm việc và đề xuất cải tiến đồ gá/chiều cao bàn.
- [ ] Sơ đồ bố trí chuyền mới (Line Layout) và Ma trận kỹ năng công nhân đa năng (Multi-skill Matrix).

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/mfg-ergonomics-line-balancing.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\mfg-ergonomics-line-balancing` (Windows) hoặc `~/.gemini/config/plugins/mfg-ergonomics-line-balancing` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/mfg-ergonomics-line-balancing/` vào `.agents/skills/mfg-ergonomics-line-balancing` hoặc `.claude/skills/mfg-ergonomics-line-balancing`.

### Cấu trúc tệp trong Repository
```text
mfg-ergonomics-line-balancing/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/mfg-ergonomics-line-balancing/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
