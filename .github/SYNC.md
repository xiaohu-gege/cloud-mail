## 手动更新 Cloud Mail

仅在手动触发时检查 maillab/cloud-mail 的 main 分支。无需本地运行或新增密钥。
在 Actions 中选择 Sync Cloud Mail upstream，选择 main 并点击 Run workflow。有更新时会直接合并，符合部署条件时会自动部署。

同步使用普通合并，保留本仓库的提交。只有 mail-worker 或 mail-vue 有变化时才调用现有的 Cloudflare 部署。
没有新提交时，日志显示 Already up to date。部署结果请查看 Deploy cloud-mail to Cloudflare Workers。
若同步已完成但部署失败，请修复错误后手动运行部署工作流。

合并冲突、上游修改工作流或同步脚本、关键配置占位符缺失时，同步会失败并保留原 main。检查 Actions 日志后手动合并。
