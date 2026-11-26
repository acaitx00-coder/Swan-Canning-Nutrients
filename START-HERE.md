# Swan–Canning 水质项目学习指南

解压到单独的目录，双击 index.html 阅读报告。用 RStudio 打开 SwanTargets.Rproj，再打开 report.Rmd 点击 Knit。已有 index.html 可离线阅读。重新编译报告需要 knitr、rmarkdown 和 Pandoc（RStudio 通常自带）。只想学习数据分析时，直接打开 analysis.R 并按 Source 即可，仅需基础 R。

## 跟着一条记录走完整个分析
打开 data/assessments.csv，找到 Southern River、2020、TN。short 为 pass，long 为 fail。单位是一条“集水区 × 考核年 × 营养盐”的决策记录。原始表 pdf_page 对应 PDF 阅读器从 1 开始的页码。逐次采样的浓度不在此文件中。

1. 在 analysis.R 里运行到 stopifnot。看 table(x$catchment,x$year,x$nutrient) 怎样识别缺行和重复行。2018 年 South Belmont 的 nd 是数据表里真实保留的一行。
2. 运行分类代码，再用 subset(x,catchment=="Southern River")。刚才那条记录进入 Long only failed。对于 Ellen Brook，原表两个 fail 合为 Short failed，因为第二阶段不能单独判定。
3. 阅读 scores()。问“所有可评估记录中有多少达到长期目标”时，TN 的分母是 74。问“通过第一关后有多少达到长期目标”时，分母变成 69。两种问题的分子都是 26。
4. 用 report.Rmd 对照热图代码。match() 决定格子位置，颜色来自 stage。逐项核对 report 和 results/annual.csv 中的年度数值。
5. 练习：把 TP 换成 TN 后，哪些集水区五年始终通过长期目标？用 subset(x,nutrient=="TN" & long=="pass") 后对 catchment 计数。答案是 Canning River、Helena River 和 Susannah Brook。第二道练习：为什么不能把年度折线下降写成“浓度逐年升高”？考虑三年重叠窗口、缺测和分类结果没有浓度大小。

## 从零收集
collect.py 使用 Python 3 和 pypdf 5 或更新版本。先运行 python -m pip install pypdf，再在项目目录执行 python collect.py。也可先下载官方 PDF 后执行 python collect.py 本地PDF路径。脚本验证源文件 SHA-256，从 PDF 第 7–8 页提取两个表，验证行数和键，再写入 CSV。日常 R 分析直接使用已附的 CSV，无需重新联网。原始报告地址在英文报告和 collect.py 中。
 
## 文件
analysis.R 生成四个结果 CSV。report.Rmd 调用这份脚本并绘图。report.css 控制网页排版。results/audited_assessments.csv 保留原始判定和派生分类，便于追溯。本项目供学习使用，英文报告基于 2016–2020 考核期，可用于练习历史数据解读。

