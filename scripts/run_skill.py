#!/usr/bin/env python3
"""Python runner and input validator for mfg-ergonomics-line-balancing."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "299",
  "slug": "mfg-ergonomics-line-balancing",
  "title": "Cân bằng chuyền sản xuất (Line Balancing) và cải thiện công thái học",
  "description": "Đo thời gian thao tác (Time Study), tính Takt Time và cân bằng tải giữa các trạm trên chuyền sản xuất để xóa bỏ nút thắt cổ chai, kết hợp cải thiện công thái học (Ergonomics) giúp giảm mệt mỏi và chấn thương cho công nhân.",
  "category": "Sản xuất, Chất lượng, ISO & An toàn",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Nhu cầu sản lượng và thời gian ca",
      "detail": "Số lượng sản phẩm cần hoàn thành trong ngày/ca và tổng số phút làm việc thực tế khả dụng mỗi ca."
    },
    {
      "field": "Danh sách công đoạn trên chuyền",
      "detail": "Thứ tự các bước lắp ráp/gia công, số lượng công nhân hiện tại ở mỗi trạm và yêu cầu kỹ năng đặc thù."
    },
    {
      "field": "Dữ liệu đo thời gian (Time Study)",
      "detail": "Thời gian hoàn thành thực tế của từng công đoạn (đo lặp lại tối thiểu 5-10 chu kỳ cho mỗi trạm)."
    },
    {
      "field": "Điều kiện thể chất tại trạm",
      "detail": "Chiều cao bàn làm việc, ghế ngồi, trọng lượng vật nâng, tần suất lặp lại thao tác và độ chiếu sáng."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Tính Takt Time dựa trên nhu cầu khách hàng",
      "actions": [
        "Xác định Thời gian sản xuất khả dụng trong ca (Available Time - đã trừ thời gian nghỉ giải lao, họp đầu ca, 5S cuối ca).",
        "Chia Thời gian khả dụng cho Sản lượng mục tiêu để ra Takt Time (nhịp độ yêu cầu: cứ bao nhiêu giây phải ra 1 sản phẩm)."
      ]
    },
    {
      "stepTitle": "Đo thời gian thực tế (Time Study) và vẽ Biểu đồ Yamazumi",
      "actions": [
        "Bấm giờ từng công đoạn nhỏ trên chuyền (bằng đồng hồ bấm giây hoặc quay video) qua nhiều chu kỳ, loại bỏ các giá trị bất thường và tách riêng thời gian Gia tăng giá trị (VA) với Không gia tăng giá trị (NVA).",
        "Vẽ biểu đồ cột chồng Yamazumi cho tất cả các trạm làm việc kèm đường ngang Takt Time để nhìn rõ trạm nào vượt quá Takt Time (Nút thắt - Bottleneck) và trạm nào bị non tải."
      ]
    },
    {
      "stepTitle": "Tái phân bổ thao tác để Cân bằng chuyền (Line Balancing)",
      "actions": [
        "Áp dụng ECRS (Eliminate - Combine - Rearrange - Simplify): loại bỏ thao tác thừa trước, sau đó chuyển bớt các bước nhỏ từ trạm quá tải sang trạm non tải lân cận.",
        "Nếu có 1 trạm không thể chia nhỏ hơn Takt Time, cân nhắc bố trí 2 người/2 máy chạy song song cho riêng trạm đó, hoặc cải tiến đồ gá để rút ngắn Cycle Time."
      ]
    },
    {
      "stepTitle": "Đánh giá và cải thiện Công thái học (Ergonomics) tại trạm",
      "actions": [
        "Kiểm tra vùng với tay và chiều cao bàn thao tác: giữ vật tư thường dùng trong vùng với tay tự nhiên (khoảng 35-45cm trước mặt), tránh để công nhân phải vặn xoắn cột sống hoặc nâng tay quá vai.",
        "Bổ sung thảm chống mỏi cho vị trí đứng lâu, điều chỉnh độ cao ghế/bàn phù hợp (khuỷu tay ngang mặt bàn), sử dụng xe nâng thủy lực hoặc con lăn trượt cho kiện hàng nặng."
      ]
    },
    {
      "stepTitle": "Chạy thử nghiệm bố cục mới và theo dõi hiệu suất cân bằng",
      "actions": [
        "Thử nghiệm sơ đồ chuyền mới trên thực tế, đào tạo công nhân đa năng (Cross-training) ở các trạm mới ghép.",
        "Tính lại Chỉ số cân bằng chuyền (Line Balancing Efficiency %) và theo dõi sản lượng thực tế sau 1 tuần ổn định."
      ]
    }
  ],
  "rules": [
    "Takt Time = Thời gian làm việc khả dụng trong ca (giây) / Sản lượng mục tiêu trong ca (sản phẩm).",
    "Số lượng nhân công lý thuyết tối thiểu = Tổng thời gian thao tác tất cả công đoạn (Sum of Cycle Times) / Takt Time.",
    "Hiệu suất cân bằng chuyền (Line Balancing Efficiency %) = [Tổng thời gian thao tác / (Số trạm thực tế x Thời gian chu kỳ của trạm lâu nhất)] x 100% (Mục tiêu >= 85%).",
    "Giới hạn nâng hạ thủ công an toàn (theo khuyến cáo công thái học cơ bản): Tránh nâng vật > 20-23kg liên tục một mình mà không có thiết bị hỗ trợ."
  ],
  "pitfalls": [
    "Bấm giờ dựa trên công nhân làm nhanh nhất trong điều kiện hoàn hảo rồi áp làm định mức chung, khiến chuyền mới chạy thực tế bị hụt hơi ngay.",
    "Chỉ tập trung chia lại việc để giảm Cycle Time mà bắt công nhân phải đứng vặn người hoặc với tay quá xa, gây đau mỏi và giảm năng suất vào cuối ca.",
    "Gộp các bước việc từ 2 trạm cách xa nhau trên mặt bằng khiến công nhân phải đi bộ qua lại nhiều hơn."
  ],
  "checklist": [
    "Bảng tính Takt Time và Bảng đo thời gian thao tác (Time Study Sheet) chi tiết từng bước.",
    "Biểu đồ Yamazumi Trước và Sau khi cân bằng chuyền kèm chỉ số Line Balancing Efficiency %.",
    "Checklist đánh giá Công thái học (Ergonomics Audit) tại từng trạm làm việc và đề xuất cải tiến đồ gá/chiều cao bàn.",
    "Sơ đồ bố trí chuyền mới (Line Layout) và Ma trận kỹ năng công nhân đa năng (Multi-skill Matrix)."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
