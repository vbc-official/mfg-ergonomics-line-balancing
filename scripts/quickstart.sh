#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="299"
SKILL_SLUG="mfg-ergonomics-line-balancing"
REPO_URL="https://github.com/vbc-official/mfg-ergonomics-line-balancing.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Nhu cầu sản lượng và thời gian ca" "Số lượng sản phẩm cần hoàn thành trong ngày/ca và tổng số phút làm việc thực tế khả dụng mỗi ca."
  printf '  - %s: %s\n' "Danh sách công đoạn trên chuyền" "Thứ tự các bước lắp ráp/gia công, số lượng công nhân hiện tại ở mỗi trạm và yêu cầu kỹ năng đặc thù."
  printf '  - %s: %s\n' "Dữ liệu đo thời gian (Time Study)" "Thời gian hoàn thành thực tế của từng công đoạn (đo lặp lại tối thiểu 5-10 chu kỳ cho mỗi trạm)."
  printf '  - %s: %s\n' "Điều kiện thể chất tại trạm" "Chiều cao bàn làm việc, ghế ngồi, trọng lượng vật nâng, tần suất lặp lại thao tác và độ chiếu sáng."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Bảng tính Takt Time và Bảng đo thời gian thao tác (Time Study Sheet) chi tiết từng bước."
  printf '%s\n' "2. [ ] Biểu đồ Yamazumi Trước và Sau khi cân bằng chuyền kèm chỉ số Line Balancing Efficiency %."
  printf '%s\n' "3. [ ] Checklist đánh giá Công thái học (Ergonomics Audit) tại từng trạm làm việc và đề xuất cải tiến đồ gá/chiều cao bàn."
  printf '%s\n' "4. [ ] Sơ đồ bố trí chuyền mới (Line Layout) và Ma trận kỹ năng công nhân đa năng (Multi-skill Matrix)."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Tính Takt Time dựa trên nhu cầu khách hàng"
  printf '   - %s\n' "Xác định Thời gian sản xuất khả dụng trong ca (Available Time - đã trừ thời gian nghỉ giải lao, họp đầu ca, 5S cuối ca)."
  printf '   - %s\n' "Chia Thời gian khả dụng cho Sản lượng mục tiêu để ra Takt Time (nhịp độ yêu cầu: cứ bao nhiêu giây phải ra 1 sản phẩm)."
  printf '%s\n' "2. Đo thời gian thực tế (Time Study) và vẽ Biểu đồ Yamazumi"
  printf '   - %s\n' "Bấm giờ từng công đoạn nhỏ trên chuyền (bằng đồng hồ bấm giây hoặc quay video) qua nhiều chu kỳ, loại bỏ các giá trị bất thường và tách riêng thời gian Gia tăng giá trị (VA) với Không gia tăng giá trị (NVA)."
  printf '   - %s\n' "Vẽ biểu đồ cột chồng Yamazumi cho tất cả các trạm làm việc kèm đường ngang Takt Time để nhìn rõ trạm nào vượt quá Takt Time (Nút thắt - Bottleneck) và trạm nào bị non tải."
  printf '%s\n' "3. Tái phân bổ thao tác để Cân bằng chuyền (Line Balancing)"
  printf '   - %s\n' "Áp dụng ECRS (Eliminate - Combine - Rearrange - Simplify): loại bỏ thao tác thừa trước, sau đó chuyển bớt các bước nhỏ từ trạm quá tải sang trạm non tải lân cận."
  printf '   - %s\n' "Nếu có 1 trạm không thể chia nhỏ hơn Takt Time, cân nhắc bố trí 2 người/2 máy chạy song song cho riêng trạm đó, hoặc cải tiến đồ gá để rút ngắn Cycle Time."
  printf '%s\n' "4. Đánh giá và cải thiện Công thái học (Ergonomics) tại trạm"
  printf '   - %s\n' "Kiểm tra vùng với tay và chiều cao bàn thao tác: giữ vật tư thường dùng trong vùng với tay tự nhiên (khoảng 35-45cm trước mặt), tránh để công nhân phải vặn xoắn cột sống hoặc nâng tay quá vai."
  printf '   - %s\n' "Bổ sung thảm chống mỏi cho vị trí đứng lâu, điều chỉnh độ cao ghế/bàn phù hợp (khuỷu tay ngang mặt bàn), sử dụng xe nâng thủy lực hoặc con lăn trượt cho kiện hàng nặng."
  printf '%s\n' "5. Chạy thử nghiệm bố cục mới và theo dõi hiệu suất cân bằng"
  printf '   - %s\n' "Thử nghiệm sơ đồ chuyền mới trên thực tế, đào tạo công nhân đa năng (Cross-training) ở các trạm mới ghép."
  printf '   - %s\n' "Tính lại Chỉ số cân bằng chuyền (Line Balancing Efficiency %) và theo dõi sản lượng thực tế sau 1 tuần ổn định."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Takt Time = Thời gian làm việc khả dụng trong ca (giây) / Sản lượng mục tiêu trong ca (sản phẩm)."
  printf '  * %s\n' "Số lượng nhân công lý thuyết tối thiểu = Tổng thời gian thao tác tất cả công đoạn (Sum of Cycle Times) / Takt Time."
  printf '  * %s\n' "Hiệu suất cân bằng chuyền (Line Balancing Efficiency %) = [Tổng thời gian thao tác / (Số trạm thực tế x Thời gian chu kỳ của trạm lâu nhất)] x 100% (Mục tiêu >= 85%)."
  printf '  * %s\n' "Giới hạn nâng hạ thủ công an toàn (theo khuyến cáo công thái học cơ bản): Tránh nâng vật > 20-23kg liên tục một mình mà không có thiết bị hỗ trợ."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
