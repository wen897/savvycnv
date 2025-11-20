#!/bin/bash
# ========================
# SavvyCNV 批量分析脚本（无对照组，已修改参数）
# ========================

# 路径设置
CLASSPATH="/data/liyaowen/SavvySuite-master:/data/liyaowen/gatk-4.6.2.0/Jama-1.0.3.jar"
export CLASSPATH

# 参数设置
BIN_SIZE=200               # 改为 200，匹配日志 divider
TRANS_PROB=0.1             # 改为 0.1，匹配 mosaic 模式
CUTOFF=0.25
MAX_NOISE=0.3
MIN_READS=20
MIN_PROB=10
HOM_DEL_FLOOR=0.1

# 输入输出路径
INPUT_DIR="/data/liyaowen/software/savvycnv-ICR96/CoverageBinner"
OUTPUT_DIR="/data/liyaowen/software/savvycnv-ICR96/output"
mkdir -p "$OUTPUT_DIR"

# 自动获取所有 coverageBinner 文件（全部作为 case）
CASE_FILES=()
for f in "$INPUT_DIR"/*.coverageBinner; do
    CASE_FILES+=("$f")
done

TOTAL_SAMPLES=${#CASE_FILES[@]}
if [ "$TOTAL_SAMPLES" -lt 6 ]; then
  SV=0
else
  SV=5
fi

echo "检测到 $TOTAL_SAMPLES 个样本，将全部作为 case 进行 CNV 分析"
echo "奇异向量数量 (sv): $SV"

# 执行 CNV 分析（无 control 组）
java -Xmx30g SavvyCNV \
  -d $BIN_SIZE \
  -trans $TRANS_PROB \
  -cutoff $CUTOFF \
  -maxNoise $MAX_NOISE \
  -minReads $MIN_READS \
  -minProb $MIN_PROB \
  -homDelFloor $HOM_DEL_FLOOR \
  -sv $SV \
  -case "${CASE_FILES[@]}" \
  -data \
  -g \
  -headers \
  -mosaic \
  > "$OUTPUT_DIR/cnv_list.csv" 2> "$OUTPUT_DIR/log_messages.txt"

echo "CNV 分析已完成！结果已保存到: $OUTPUT_DIR"
