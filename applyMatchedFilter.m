% Helpers/applyMatchedFilter.m (新建)
function rxSymbols = applyMatchedFilter(rxBaseband, config)
% RRC 匹配滤波器 (与发送端相同)

persistent rrcRxFilter;
% (为简单起见，每次都重建)
rrcRxFilter = rcosdesign(config.rrcRolloff, config.rrcSpan, ...
                         config.samplesPerSymbol, 'sqrt');

% 1. 匹配滤波
rxFiltered = filter(rrcRxFilter, 1, rxBaseband);

% 2. 补偿总延迟并下采样
% 总延迟 = TX 滤波器延迟 + RX 滤波器延迟
% TX delay = rrcSpan * L / 2
% RX delay = rrcSpan * L / 2
% Total delay = rrcSpan * L
totalDelay = config.rrcSpan * config.samplesPerSymbol;

% 最佳采样点 (符号峰值) 发生在 totalDelay + 1, totalDelay + L + 1, ...
sample_indices = (totalDelay + 1) : config.samplesPerSymbol : length(rxFiltered);
rxSymbols = rxFiltered(sample_indices);

% 截断到所需的总符号数
if length(rxSymbols) > config.totalSymbols
    rxSymbols = rxSymbols(1:config.totalSymbols);
elseif length(rxSymbols) < config.totalSymbols
    padLen = config.totalSymbols - length(rxSymbols);
    rxSymbols = [rxSymbols; zeros(padLen, 1)]; % 补零
end

end