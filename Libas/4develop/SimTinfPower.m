

% first make simulated distributions of correlation coefficients, vectors
% of 10
xi1 = [];
xi2 = [];
for rep = 1:200
    for simloop = 1:100
        changefactor = 1+simloop/300;
        for subjectloop = 1:120

            xi1(simloop, subjectloop, :) = rand(1,10)-.3;

            xi2(simloop, subjectloop, :) = (rand(1,10) -.3) *changefactor;

        end
    end

    % Run ANOVA on each of the simulated datasets
    for simloop = 1:100
        for subloop = 2:120
            pre = squeeze(xi1(simloop, 1:subloop, :));
            post = squeeze(xi2(simloop, 1:subloop, :));
            [~, values] = evalc('feval(@rmANOVAsim, pre, post)');
            Fmat(simloop, subloop, rep) = table2array(values.ranova(3,4));
        end
        if simloop/10 == round(simloop/10), disp(['effect size' num2str(simloop) 'out of 100']), end
    end
    disp(rep)
end

%%
a = zeros(1, size(Fmat, 1));
Fmat2d = mean(Fmat,3);
surf(Fmat2d(:, 15:120));
for effect = 1:100
    temp = find(Fmat2d(effect,15:end)>4.01, 1);
    if~isempty(temp)
    a(effect) = temp; 
    end
end
plot(a)

%% 95% CIs for mid-Effect size in 38 people
midES = squeeze(mean(Fmat(:, 38, :), 1));
ci_95 = prctile(midES, [2.5 97.5], 1);
hist(midES)
%% now loop over the data and find effect sizes and decision indices
function [results] = rmANOVAsim(pre, post)
% Assume data is organized as:
% pre  = [n x 10] matrix of pre-intervention scores
% post = [n x 10] matrix of post-intervention scores

results = struct();
    
    % Simulate or index your data to size n
    % Replace these with your actual data subsets
    pre_data  = pre;
    post_data = post;
    
    % Stack pre and post: each row is a subject, cols = [pre1..pre10, post1..post10]
    Y = [pre_data, post_data];
    
    % Within-subject factor: Time (pre=1, post=2), repeated across 10 variables
    % Use fitrm + ranova for repeated measures
    
    % Build table
    varNames = [strcat("pre",  string(1:10)), strcat("post", string(1:10))];
    T = array2table(Y, 'VariableNames', varNames);
    
    % Define the within-subject design
    % 2 time points x 10 variables
    Time = categorical([ones(10,1); 2*ones(10,1)]);
    Var  = categorical(repmat((1:10)', 2, 1));
    withinDesign = table(Time, Var, 'VariableNames', {'Time','Variable'});
    
    % Fit repeated measures model
    rm = fitrm(T, 'pre1-post10 ~ 1', 'WithinDesign', withinDesign);
    
    % Run repeated measures ANOVA
    ranovaResults = ranova(rm, 'WithinModel', 'Time*Variable');
    
    % Extract the multivariate test (Wilks' Lambda etc.) for Time effect
    mvResults = multcompare(rm, 'Time'); % optional pairwise
    mauchtable = mauchly(rm);            % Mauchly's sphericity test
    epsilontable = epsilon(rm);          % Greenhouse-Geisser / Huynh-Feldt
    
    % Store key result: p-value for Time main effect
    % Row 1 in ranovaResults is typically the Time effect

    results.ranova  = ranovaResults;
    results.mauchly = mauchtable;
    results.epsilon = epsilontable;
    
    disp(ranovaResults);
end

