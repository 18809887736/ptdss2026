# 业务需求图解 / Business requirements diagrams

[电力交易辅助决策系统 业务需求.md](../电力交易辅助决策系统%20业务需求.md) 的 7 张图解，标签全部中英双语。HTML 文件用浏览器打开，SVG 文件在浏览器或 Markdown 里都能直接看。
Seven diagrams for the business requirements document, all with bilingual labels. Open the HTML files in a browser; the SVG files display in a browser or directly in Markdown.

| # | 图 / Figure | 文件 / File | 要点 / Takeaway |
| --- | --- | --- | --- |
| 1 | 全景：41 个业务事项 / Overview: 41 items | [01-全景-41个事项.html](01-全景-41个事项.html)（可点击 / interactive） | 流程内 32 项加支撑 9 项合成 41 项，其中 20 项带着文档自己标注的未决问题 / 32 in-flow items and 9 supporting ones make up the 41; 20 carry an open issue the document flags itself |
| 2 | 通用业务规则 / General business rules | [02-通用业务规则.html](02-通用业务规则.html) | 96 并 24 是电量求和、电价和功率取平均；联络线负为卖出、正为买入；缺失数据既不补零也不进平均 / Merging 96 into 24 sums volume and averages price and power; a negative tie-line value sells and a positive one buys; missing data is neither zero-filled nor averaged |
| 3 | 关键公式 / Key formulas | [03-关键公式.html](03-关键公式.html) | 事项 1 与事项 4 的竞价空间公式不同，事项 15 的价差方向待确认 / The bidding-space formulas in items 1 and 4 differ, and the spread direction in item 15 is open |
| 4 | 申报路径 / Declaration paths | [04-申报路径.svg](04-申报路径.svg) | 审核环节是推定，原需求只写了超阈值申报需主管审批 / The review step is presumed; the original text only asks for supervisor approval above a threshold |
| 5 | 申报时间窗 / Declaration timelines | [05-申报时间窗.svg](05-申报时间窗.svg) | 省间现货任一次申报成功即算已申报；集中竞价已成功的数据锁定，重报只报未报和失败部分 / For inter-provincial spot any one successful declaration counts as done; for centralized bidding successful rows lock, so a resubmission covers only the unsubmitted and failed parts |
| 6 | 结算单填报流程 / Settlement entry flow | [06-结算单填报流程.svg](06-结算单填报流程.svg) | 只有冲突和新增会改动科目库，正常项直接入库 / Only conflicts and new subjects touch the subject library; normal lines go straight to storing |
| 7 | 角色权限矩阵 / Role permission matrix | [07-角色权限矩阵.html](07-角色权限矩阵.html) | 审批权在交易主管，配置权在运营运维，两者互不交叉 / Approval sits with the trading supervisor, configuration with operations and maintenance, and the two never overlap |

## 可直接显示的三张图 / The three SVG diagrams

![申报路径 / Declaration paths](04-申报路径.svg)

![申报时间窗 / Declaration timelines](05-申报时间窗.svg)

![结算单填报流程 / Settlement entry flow](06-结算单填报流程.svg)
