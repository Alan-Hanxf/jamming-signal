% Helpers/applyPulseShaping.m (新建)
function txBaseband = applyPulseShaping(syms, config)
% RRC 发送滤波器 (Root-Raised Cosine)

persistent rrcTxFilter;

% 检查是否需要重建滤波器 (如果关键参数变化)
% (为简单起见，这里每次都重建，你也可以用 persistent 优化)
rrcTxFilter = rcosdesign(config.rrcRolloff, config.rrcSpan, ...
                         config.samplesPerSymbol, 'sqrt');

% 1. 上采样 (在符号之间插入 L-1 个 0)
syms_upsampled = upsample(syms, config.samplesPerSymbol);

% 2. 脉冲成形滤波
% 填充尾部以允许滤波器完全响应
padLen = config.rrcSpan * config.samplesPerSymbol;
syms_upsampled_padded = [syms_upsampled; zeros(padLen, 1)];

txBaseband_full = filter(rrcTxFilter, 1, syms_upsampled_padded);

% 3. 补偿滤波器延迟
% RRC 滤波器 (rcosdesign) 的群延迟是滤波器跨度的一半
delay = config.rrcSpan * config.samplesPerSymbol / 2;
txBaseband = txBaseband_full(delay + 1 : end);

% 截断到所需的总长度
if length(txBaseband) > config.N
    txBaseband = txBaseband(1:config.N);
end

end