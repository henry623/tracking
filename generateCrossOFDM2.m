% 生成OFDM网格与时域信号，跨频段
function [grid, rawSignal]=generateCrossOFDM2(simSettings)

nSymbol = simSettings.nSymbol;
% code = repmat(simSettings.code,1,3);
code = simSettings.code;
Nu = simSettings.Nu;
numBand = simSettings.numBand;
NFFT = simSettings.NFFT;

grid = zeros(nSymbol,NFFT,numBand);
rawSignal = zeros(4,nSymbol*NFFT);
%disp(size(rawSignal,1));%4
%disp(size(rawSignal,2));

%将code中的四行10230列数据装入矩阵grid中

for i = 1:numBand
  for j = 1:nSymbol
      if j == nSymbol
          temp = code(i,1+(j-1)*Nu:end);
          grid(j,8:8+size(temp,2)-1,i) = temp;
      else
          temp = code(i,1+(j-1)*Nu:j*50);
          grid(j,8:8+Nu-1,i) = temp;
      end
  end
end

for i = 1:nSymbol
  for j = 1:numBand
      rawSignal(j,(i-1)*NFFT+1:i*NFFT) = ifft(grid(i,:,j), NFFT);
  end
end



% for i=1:nSymbol
%     if i==nSymbol
%         temp = code(1+(i-1)*Nu*numBand:end);
%         for j=1:ceil(size(temp,2)/Nu)
%             grid(i,8:8+size(temp,2)-1,j) = temp;
%         end
%     else
%         temp = code(1+(i-1)*Nu*numBand:i*Nu*numBand);
%         for j=1:numBand
%             grid(i,8:8+Nu-1,j) = temp(1+(j-1)*Nu:1+j*Nu-1);
%         end
%     end

%     % temp = code(1+(i-1)*Nu*numBand:i*Nu*numBand);
%     % for j=1:numBand
%     %     grid(i,8:8+Nu-1,j) = temp(1+(j-1)*Nu:1+j*Nu-1);
%     % end

%     for j=1:numBand
%         rawSignal(j,(i-1)*NFFT+1:i*NFFT) = ifft(grid(i,:,j),NFFT); % 对资源网格进行IFFT
%     end
% end
%disp(size(rawSignal,1));%4
%disp(size(rawSignal,2));