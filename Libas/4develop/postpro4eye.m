function [vert_out, hori_out, verticalevents1, verticalevents2, horizontalevents] = postpro4eye(matfilename)

data_in = load(matfilename);

data = data_in.Mat3D(:,1950:end,:);

vertical1_2D = squeeze(data(37, :, :)-data(241, :, :));
vertical2_2D = squeeze(data(18, :, :)-data(238, :, :));
horizontal_2D = squeeze(data(252, :, :)-data(226, :, :));

%figure(101)

for trial = 1: size(data, 3)

    [PKS1, location1] = findpeaks(vertical1_2D(:, trial));
    [PKS2, location2] = findpeaks(vertical2_2D(:, trial));
    [PKS3, location3] = findpeaks(horizontal_2D(:, trial));

    location1_filt = location1(PKS1>3*std(vertical1_2D(:, trial)));
    location2_filt = location2(PKS2>3*std(vertical2_2D(:, trial)));
    location3_filt = location3(PKS3>3*std(horizontal_2D(:, trial)));

    verticalevents1(trial) = sum(abs(PKS1)>4*std(vertical1_2D(:, trial)));
    verticalevents2(trial) = sum(abs(PKS2)>4*std(vertical2_2D(:, trial)));
    horizontalevents(trial) = sum(abs(PKS3)>4*std(horizontal_2D(:, trial)));

    % subplot(3,1,1), plot(vertical1_2D(:, trial)), hold on, plot(location1_filt, 100, '*'), hold off
    % subplot(3,1,2), plot(vertical2_2D(:, trial)), hold on, plot(location2_filt, 100, '*'), hold off
    % subplot(3,1,3), plot(horizontal_2D(:, trial)), hold on, plot(location3_filt, 100, '*'), hold off  

end

   verticalevents_both = (verticalevents1 + verticalevents2); 
   vert_out = length(verticalevents_both(verticalevents_both >=2));
   hori_out = sum(horizontalevents);






