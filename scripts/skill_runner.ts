import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
