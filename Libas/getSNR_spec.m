function [SNRspec] = getSNR_spec(filemat, noisebins)
% % NOTE: when applying the function, if e.g, your tagging frequency falls into bin 13, exclude that bin and its two neighboring bins (12 and 14). 
% Then run the function on the remaining bins, which are assumed to contain only noise, but not harmonics or another tagging frequency.
% [SNRspec] = getSNR_spec(filemat, [9, 10, 11, 15, 16, 17]);% the 6hz ia 13bin

for fileindex = 1: size(filemat,1); 
    
    [rawspec,File,Path,FilePath,NTrialAvgVec,StdChanTimeMat,...
	SampRate,AvgRef,Version,MedMedRawVec,MedMedAvgVec,EegMegStatus]=ReadAvgFile(deblank(filemat(fileindex,:))); 
    
    divmat = repmat(mean(rawspec(:, noisebins), 2), 1, size(rawspec,2)); 
    
    SNRspec  = rawspec./divmat; 
    
    SaveAvgFile([FilePath '.SNRspec'],SNRspec,NTrialAvgVec,StdChanTimeMat, ...
    SampRate,MedMedRawVec,MedMedAvgVec,EegMegStatus)
    
end


