# Báo cáo Day 16 · Triển khai chatbot trên cloud

> Lưu ý: AWS và Google Cloud cá nhân đều bị chặn ở bước kích hoạt billing do
> thẻ Visa dùng để xác minh thanh toán không hoạt động. Để không chậm tiến độ
> hoàn thành bài, lượt chạy được chuyển sang GitHub Codespaces. Phương án này
> cần giảng viên chấp thuận vì không phải ECS Fargate hoặc Cloud Run được liệt
> kê trong đề gốc.

## Lượt chạy

| Trường | Giá trị |
| --- | --- |
| Cloud và cách triển khai | GitHub Codespaces · GHCR image chạy bằng Docker |
| Tên lab và Region | `day16-evidence-jjww5wp77jpgfjgr9` · `SouthEastAsia` |
| Release, provider và model | `v1` · `openrouter` · `nvidia/nemotron-3.5-lightning:free` |
| Image digest | `sha256:9ddf6cae6ad547a85550cf204fee1ee253f055ed55c18aa8ce926c987e3ceb46` |

GHCR image đã được pull công khai bằng đúng digest trên. Codespace dùng máy
`basicLinux32gb` (2 cores, 8 GB RAM), chạy container trên cổng 8080 và forward
qua HTTPS trong thời gian kiểm chứng.

## Deploy và kiểm chứng API

Endpoint của lượt chạy trước cleanup:

```text
https://day16-evidence-jjww5wp77jpgfjgr9-8080.app.github.dev
```

Kết quả health và version:

```json
{"status":"ok"}
{"version":"v1","provider":"openrouter","model":"nvidia/nemotron-3.5-lightning:free"}
```

Kết quả smoke test:

```text
DAY16_SMOKE {"status": "ok", "version": "v1", "model": "nvidia/nemotron-3.5-lightning:free", "provider": "openrouter", "request_id": "5080e6df4d704fd0aa100a42d0837916", "reply": "Theo hướng dẫn Day 16, việc triển khai chatbot trên cloud gồm lưu image vào registry, chạy container trên dịch vụ compute managed và thu thập log; trên AWS là ECR/ECS Fargate/CloudWatch, còn GCP là Artifact Registry/Cloud Run/Cloud Logging."}
```

## Đối chiếu log

Log container khớp `request_id`, release và request thành công:

```text
INFO: chat_ok request_id=5080e6df4d704fd0aa100a42d0837916 version=v1 latency_ms=6912 tool_calls=3
INFO: 172.17.0.1:46280 - "POST /chat HTTP/1.1" 200 OK
```

## Danh tính, đường request và secret

- Người triển khai: tài khoản GitHub `hungvueducation-hash`, qua GitHub CLI.
- Runtime: container trong Codespace của chính repository; không có AWS IAM
  role hoặc Google Cloud service account vì đây là phương án thay thế.
- Đường request: máy kiểm chứng → Codespaces public HTTPS port forwarding →
  port 8080 của container → FastAPI/LangChain → OpenRouter free model.
- `LLM_API_KEY` được lưu ở GitHub Codespaces repository secret, inject vào
  môi trường Codespace và chuyển vào container lúc khởi động. Key không nằm
  trong image, Git hoặc báo cáo.

## Dọn tài nguyên

Đã chạy các bước cleanup sau khi lưu smoke test và log:

```text
gh codespace delete --codespace day16-evidence-jjww5wp77jpgfjgr9 --force
gh secret delete LLM_API_KEY --app codespaces --repo hungvueducation-hash/K5-L3-Track2-DAY16-VuTienHung-2A202603882-CloudDeployment4AI
gh api --method DELETE /user/packages/container/day16-cloud-chatbot
```

Đã xác minh Codespace không còn trong danh sách và API GHCR trả `404` cho
package đã xóa. Receipt:

```text
cleanup_ok lab=day16-evidence provider=codespaces codespace=deleted secret=deleted ghcr=deleted
```

## Phần tự chọn hoặc lỗi còn gặp

- Google Cloud project có billing account đóng nên Cloud Run không deploy được.
- AWS account chưa kích hoạt subscription cho CloudFormation/ECS/EC2.
- Không thể hoàn tất xác minh thanh toán trên cả hai nền tảng do thẻ Visa không
  hoạt động. Vì vậy phương án GitHub Codespaces được chọn để bảo đảm tiến độ
  hoàn thành và vẫn cung cấp đủ chuỗi bằng chứng deploy, verify, log, cleanup.
- Hugging Face yêu cầu PRO cho Docker Spaces và credit trả trước cho Inference.
- Gemini API free tier không khả dụng cho project của key hiện tại.
- OpenRouter free router ban đầu chọn model quá nhỏ; model Nemotron cụ thể đã
  hoàn thành tool calling thành công với `tool_calls=3`.

