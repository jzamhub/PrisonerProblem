classdef PrisonersBoxesMonteCarloApp < handle
    %PrisonersBoxesMonteCarloApp Demonstrate the prisoners and boxes problem.

    properties (Constant, Access = private)
        DefaultNumBoxes = 100
    end

    properties (Access = private)
        UIFigure matlab.ui.Figure
        MainGrid matlab.ui.container.GridLayout
        ControlPanel matlab.ui.container.Panel
        ControlGrid matlab.ui.container.GridLayout
        BoxesField matlab.ui.control.NumericEditField
        TrialsField matlab.ui.control.NumericEditField
        RunButton matlab.ui.control.Button
        ExampleButton matlab.ui.control.Button
        ExplanationLabel matlab.ui.control.Label
        ButtonHelpLabel matlab.ui.control.Label
        StatusLabel matlab.ui.control.Label
        RandomExactLabel matlab.ui.control.Label
        CycleEstimateLabel matlab.ui.control.Label
        CycleTheoryLabel matlab.ui.control.Label
        CycleTheoryAxes matlab.ui.control.UIAxes
        ProbabilityAxes matlab.ui.control.UIAxes
        BoxesAxes matlab.ui.control.UIAxes
        PathAxes matlab.ui.control.UIAxes
        ExamplePermutation double = zeros(1, 0)
        SelectedBox double = 1
    end

    methods
        function app = PrisonersBoxesMonteCarloApp()
            createComponents(app);
            updateSetupText(app);
            runSimulation(app);

            if nargout == 0
                clear app
            end
        end

        function delete(app)
            if ~isempty(app.UIFigure) && isvalid(app.UIFigure)
                delete(app.UIFigure);
            end
        end
    end

    methods (Access = private)
        function createComponents(app)
            app.UIFigure = uifigure( ...
                'Name', 'Prisoners Boxes Monte Carlo Demo', ...
                'Position', [80 80 1320 860]);

            app.MainGrid = uigridlayout(app.UIFigure, [2 2]);
            app.MainGrid.RowHeight = {290, '1x'};
            app.MainGrid.ColumnWidth = {'1.45x', '0.85x'};
            app.MainGrid.Padding = [12 12 12 12];
            app.MainGrid.RowSpacing = 10;
            app.MainGrid.ColumnSpacing = 10;

            app.ControlPanel = uipanel(app.MainGrid);
            app.ControlPanel.Layout.Row = 1;
            app.ControlPanel.Layout.Column = 1;

            app.ControlGrid = uigridlayout(app.ControlPanel, [5 6]);
            app.ControlGrid.RowHeight = {'fit', 'fit', 'fit', 'fit', 58};
            app.ControlGrid.ColumnWidth = {24, 90, 28, 120, 120, 340};
            app.ControlGrid.Padding = [10 10 10 10];
            app.ControlGrid.RowSpacing = 8;
            app.ControlGrid.ColumnSpacing = 5;

            lbl = uilabel(app.ControlGrid, ...
                'Text', 'Box', ...
                'HorizontalAlignment', 'right');
            lbl.Layout.Row = 1;
            lbl.Layout.Column = 1;

            app.BoxesField = uieditfield(app.ControlGrid, 'numeric', ...
                'RoundFractionalValues', 'on', ...
                'Limits', [2 500], ...
                'LowerLimitInclusive', 'on', ...
                'Value', app.DefaultNumBoxes, ...
                'ValueChangedFcn', @(~, ~) handleBoxesChanged(app));
            app.BoxesField.Layout.Row = 1;
            app.BoxesField.Layout.Column = 2;

            lbl = uilabel(app.ControlGrid, ...
                'Text', 'Trial', ...
                'HorizontalAlignment', 'right');
            lbl.Layout.Row = 1;
            lbl.Layout.Column = 3;

            app.TrialsField = uieditfield(app.ControlGrid, 'numeric', ...
                'RoundFractionalValues', 'on', ...
                'Limits', [100 1e6], ...
                'LowerLimitInclusive', 'on', ...
                'Value', 1000);
            app.TrialsField.Layout.Row = 1;
            app.TrialsField.Layout.Column = 4;

            app.RunButton = uibutton(app.ControlGrid, ...
                'Text', 'Run Monte Carlo', ...
                'ButtonPushedFcn', @(~, ~) runSimulation(app));
            app.RunButton.Layout.Row = 1;
            app.RunButton.Layout.Column = 5;

            app.ExampleButton = uibutton(app.ControlGrid, ...
                'Text', 'New Example Permutation', ...
                'ButtonPushedFcn', @(~, ~) updateExample(app, true));
            app.ExampleButton.Layout.Row = 1;
            app.ExampleButton.Layout.Column = 6;

            app.ExplanationLabel = uilabel(app.ControlGrid, ...
                'WordWrap', 'on', ...
                'Text', '');
            app.ExplanationLabel.Layout.Row = 2;
            app.ExplanationLabel.Layout.Column = [1 6];

            app.ButtonHelpLabel = uilabel(app.ControlGrid, ...
                'WordWrap', 'on', ...
                'Text', '');
            app.ButtonHelpLabel.Layout.Row = 3;
            app.ButtonHelpLabel.Layout.Column = [1 6];

            app.RandomExactLabel = uilabel(app.ControlGrid, ...
                'Text', 'Random exact: pending');
            app.RandomExactLabel.Layout.Row = 4;
            app.RandomExactLabel.Layout.Column = [1 3];

            app.CycleEstimateLabel = uilabel(app.ControlGrid, ...
                'Text', 'Cycle MC: pending');
            app.CycleEstimateLabel.Layout.Row = 4;
            app.CycleEstimateLabel.Layout.Column = [4 5];

            app.CycleTheoryLabel = uilabel(app.ControlGrid, ...
                'Text', 'Cycle theory: pending');
            app.CycleTheoryLabel.Layout.Row = 5;
            app.CycleTheoryLabel.Layout.Column = [1 3];

            app.CycleTheoryAxes = uiaxes(app.ControlGrid);
            app.CycleTheoryAxes.Layout.Row = 5;
            app.CycleTheoryAxes.Layout.Column = [4 6];
            app.CycleTheoryAxes.XColor = 'none';
            app.CycleTheoryAxes.YColor = 'none';
            app.CycleTheoryAxes.Box = 'off';
            app.CycleTheoryAxes.Color = 'none';
            app.CycleTheoryAxes.Toolbar.Visible = 'off';
            app.CycleTheoryAxes.Interactions = [];
            app.CycleTheoryAxes.XTick = [];
            app.CycleTheoryAxes.YTick = [];

            app.StatusLabel = uilabel(app.ControlGrid, ...
                'Text', 'Ready', ...
                'HorizontalAlignment', 'right');
            app.StatusLabel.Layout.Row = 4;
            app.StatusLabel.Layout.Column = 6;

            updateCycleTheoryEquation(app);

            app.ProbabilityAxes = uiaxes(app.MainGrid);
            app.ProbabilityAxes.Layout.Row = 1;
            app.ProbabilityAxes.Layout.Column = 2;
            title(app.ProbabilityAxes, 'Survival Probability for 2 to 500 Boxes');
            xlabel(app.ProbabilityAxes, 'Number of boxes and prisoners');
            ylabel(app.ProbabilityAxes, 'Probability all survive');
            app.ProbabilityAxes.XGrid = 'on';
            app.ProbabilityAxes.YGrid = 'on';

            app.BoxesAxes = uiaxes(app.MainGrid);
            app.BoxesAxes.Layout.Row = 2;
            app.BoxesAxes.Layout.Column = 1;
            app.BoxesAxes.ButtonDownFcn = @(~, event) handleBoxClick(app, event);

            app.PathAxes = uiaxes(app.MainGrid);
            app.PathAxes.Layout.Row = 2;
            app.PathAxes.Layout.Column = 2;
        end

        function runSimulation(app)
            numBoxes = currentNumBoxes(app);
            maxOpens = currentMaxOpens(app);
            trials = max(100, round(app.TrialsField.Value));

            updateSetupText(app);
            app.StatusLabel.Text = sprintf('Running %d trials for %d boxes...', trials, numBoxes);
            drawnow;

            randomSuccessChance = maxOpens / numBoxes;
            randomSuccesses = sum(rand(trials, numBoxes) <= randomSuccessChance, 2);
            randomTeamSurvival = mean(randomSuccesses == numBoxes);

            cycleTeamSurvivalCount = 0;
            successfulPermutation = [];

            for trialIdx = 1:trials
                permutation = randperm(numBoxes);
                cycleLengths = permutationCycleLengths(app, permutation);
                if all(cycleLengths <= maxOpens)
                    cycleTeamSurvivalCount = cycleTeamSurvivalCount + 1;
                    if isempty(successfulPermutation)
                        successfulPermutation = permutation;
                    end
                end
            end

            cycleEstimate = cycleTeamSurvivalCount / trials;
            randomExact = randomSuccessChance ^ numBoxes;
            cycleTheory = theoreticalCycleSuccess(app);

            updateSummary(app, randomTeamSurvival, randomExact, cycleEstimate, cycleTheory, trials);
            updateProbabilityCurve(app, randomTeamSurvival, cycleEstimate);

            updateExample(app, false, successfulPermutation);
            app.StatusLabel.Text = sprintf( ...
                'Completed %d trials for %d boxes (%d opens each)', ...
                trials, numBoxes, maxOpens);
        end

        function handleBoxesChanged(app)
            app.SelectedBox = min(max(1, round(app.SelectedBox)), currentNumBoxes(app));
            updateSetupText(app);
            updateExample(app, false, []);
            app.StatusLabel.Text = sprintf('Box count set to %d. Run Monte Carlo.', ...
                currentNumBoxes(app));
        end

        function updateSetupText(app)
            numBoxes = currentNumBoxes(app);
            maxOpens = currentMaxOpens(app);
            app.ControlPanel.Title = sprintf( ...
                'Generalized Setup: %d prisoners, %d boxes, %d opens each', ...
                numBoxes, numBoxes, maxOpens);
            app.ExplanationLabel.Text = sprintf([ ...
                'Cycle-following: prisoner i starts at box i and follows the tag numbers from box to box. ', ...
                'The team survives exactly when the permutation has no cycle longer than %d. ', ...
                'Random guessing gives each prisoner probability %d/%d, so the all-survive probability is (%d/%d)^%d. ', ...
                'The closed-form cycle-strategy equation is shown to the right of the Cycle theory value.'], ...
                maxOpens, maxOpens, numBoxes, maxOpens, numBoxes, numBoxes);
            app.ButtonHelpLabel.Text = [ ...
                'Run Monte Carlo recomputes the probability estimates for the current box count and picks a winning arrangement to display.  ' ...
                'New Example Permutation keeps the same number of boxes and shows a different winning arrangement so you can inspect another path.'];
        end

        function updateSummary(app, ~, randomExact, cycleEstimate, cycleTheory, ~)
            app.RandomExactLabel.Text = sprintf( ...
                'Random exact: %.3e', randomExact);
            app.CycleEstimateLabel.Text = sprintf( ...
                'Cycle MC: %.4f', cycleEstimate);
            app.CycleTheoryLabel.Text = sprintf( ...
                'Cycle theory: %.4f', cycleTheory);
        end

        function updateCycleTheoryEquation(app)
            cla(app.CycleTheoryAxes);
            axis(app.CycleTheoryAxes, [0 1 0 1]);
            axis(app.CycleTheoryAxes, 'off');
            text(app.CycleTheoryAxes, 0.0, 0.5, ...
                '$P_{\mathrm{cycle}}(N)=1-\sum_{k=\lfloor N/2 \rfloor + 1}^{N}\frac{1}{k}$', ...
                'Interpreter', 'latex', ...
                'FontSize', 15, ...
                'HorizontalAlignment', 'left', ...
                'VerticalAlignment', 'middle');
        end

        function updateProbabilityCurve(app, ~, cycleEstimate)
            currentBoxes = currentNumBoxes(app);
            boxCounts = 2:500;
            maxOpens = floor(boxCounts / 2);
            randomCurve = (maxOpens ./ boxCounts) .^ boxCounts;
            cycleCurve = arrayfun(@(n) 1 - sum(1 ./ ((floor(n / 2) + 1):n)), boxCounts);
            currentTheory = theoreticalCycleSuccess(app);
            currentRandom = (currentMaxOpens(app) / currentBoxes) ^ currentBoxes;

            cla(app.ProbabilityAxes);
            hold(app.ProbabilityAxes, 'on');
            plot(app.ProbabilityAxes, boxCounts, randomCurve, ...
                'Color', [0.45 0.45 0.45], 'LineWidth', 1.6);
            plot(app.ProbabilityAxes, boxCounts, cycleCurve, ...
                'Color', [0.12 0.47 0.71], 'LineWidth', 2.0);
            xline(app.ProbabilityAxes, currentBoxes, ':', sprintf('N = %d', currentBoxes), ...
                'Color', [0.20 0.20 0.20], 'LineWidth', 1.1, ...
                'LabelVerticalAlignment', 'middle');
            scatter(app.ProbabilityAxes, currentBoxes, currentRandom, 45, ...
                'filled', 'MarkerFaceColor', [0.35 0.35 0.35]);
            scatter(app.ProbabilityAxes, currentBoxes, currentTheory, 55, ...
                'filled', 'MarkerFaceColor', [0.85 0.33 0.10]);
            scatter(app.ProbabilityAxes, currentBoxes, cycleEstimate, 65, ...
                '^', 'MarkerEdgeColor', [0.10 0.10 0.10], ...
                'MarkerFaceColor', [0.93 0.55 0.43], ...
                'LineWidth', 1.0);
            hold(app.ProbabilityAxes, 'off');
            xlim(app.ProbabilityAxes, [2 500]);
            ylim(app.ProbabilityAxes, [0 1]);
            legend(app.ProbabilityAxes, ...
                {'Random exact', 'Cycle theory', 'Current N', ...
                 'Random exact at current N', 'Cycle theory at current N', ...
                 'Cycle MC at current N'}, ...
                'Location', 'northeast');
        end

        function updateExample(app, advanceCounter, permutation)
            numBoxes = currentNumBoxes(app);

            if nargin < 4 || isempty(permutation)
                app.ExamplePermutation = generateSuccessfulPermutation(app, numBoxes, advanceCounter);
            else
                app.ExamplePermutation = permutation;
            end
            app.SelectedBox = min(max(1, round(app.SelectedBox)), numBoxes);
            updateBoxGrid(app);
            updatePathDiagram(app);
        end

        function permutation = generateSuccessfulPermutation(app, numBoxes, advanceCounter)
            if advanceCounter
                % Advance the random stream so repeated clicks produce a new example.
                rand(1);
            end
            permutation = drawWinningPermutation(app, numBoxes);
        end

        function permutation = drawWinningPermutation(app, numBoxes)
            maxOpens = currentMaxOpens(app);
            permutation = randperm(numBoxes);
            while any(permutationCycleLengths(app, permutation) > maxOpens)
                permutation = randperm(numBoxes);
            end
        end

        function updateBoxGrid(app)
            if isempty(app.ExamplePermutation)
                cla(app.BoxesAxes);
                return;
            end

            numBoxes = currentNumBoxes(app);
            maxOpens = currentMaxOpens(app);
            gridCols = ceil(sqrt(numBoxes));
            gridRows = ceil(numBoxes / gridCols);

            states = zeros(gridRows, gridCols);
            used = false(gridRows, gridCols);
            for boxIdx = 1:numBoxes
                [row, col] = boxToGrid(app, boxIdx, gridCols);
                used(row, col) = true;
                states(row, col) = 1;
            end

            cycleNodes = cycleFromStart(app, app.ExamplePermutation, app.SelectedBox);
            openedCount = min(numel(cycleNodes), maxOpens);
            for idx = 1:openedCount
                [row, col] = boxToGrid(app, cycleNodes(idx), gridCols);
                states(row, col) = 2;
            end
            if numel(cycleNodes) > maxOpens
                for idx = (maxOpens + 1):numel(cycleNodes)
                    [row, col] = boxToGrid(app, cycleNodes(idx), gridCols);
                    states(row, col) = 4;
                end
            end
            [row, col] = boxToGrid(app, app.SelectedBox, gridCols);
            states(row, col) = 3;

            cla(app.BoxesAxes);
            img = imagesc(app.BoxesAxes, states);
            img.ButtonDownFcn = @(~, event) handleBoxClick(app, event);
            img.PickableParts = 'all';
            colormap(app.BoxesAxes, [ ...
                1.00 1.00 1.00
                0.94 0.94 0.94
                0.67 0.83 0.97
                0.29 0.69 0.34
                0.93 0.55 0.43]);
            clim(app.BoxesAxes, [0 4]);
            app.BoxesAxes.YDir = 'reverse';
            app.BoxesAxes.DataAspectRatio = [1 1 1];
            app.BoxesAxes.XTick = [];
            app.BoxesAxes.YTick = [];
            app.BoxesAxes.Box = 'on';
            title(app.BoxesAxes, 'Click a Box to Trace the Strategy');

            subtitle(app.BoxesAxes, sprintf( ...
                'Winning arrangement: every cycle is at most %d. Selected path length = %d.', ...
                maxOpens, numel(cycleNodes)));

            fontSize = max(3, min(10, round(120 / sqrt(numBoxes))));
            hold(app.BoxesAxes, 'on');
            pathColors = zeros(0, 3);
            if ~isempty(cycleNodes)
                pathColors = repmat([0.12 0.47 0.71], numel(cycleNodes), 1);
                if numel(cycleNodes) > maxOpens
                    pathColors((maxOpens + 1):end, :) = repmat([0.85 0.33 0.10], ...
                        numel(cycleNodes) - maxOpens, 1);
                end
                pathColors(1, :) = [0.29 0.69 0.34];
            end

            for idx = 1:numel(cycleNodes)
                if idx == numel(cycleNodes)
                    break;
                end
                nextIdx = idx + 1;
                [srcRow, srcCol] = boxToGrid(app, cycleNodes(idx), gridCols);
                [dstRow, dstCol] = boxToGrid(app, cycleNodes(nextIdx), gridCols);
                deltaX = dstCol - srcCol;
                deltaY = dstRow - srcRow;
                arrowColor = pathColors(idx, :);
                line(app.BoxesAxes, [srcCol dstCol], [srcRow dstRow], ...
                    'Color', arrowColor, ...
                    'LineWidth', 1.4, ...
                    'PickableParts', 'none');
                quiver(app.BoxesAxes, srcCol, srcRow, deltaX, deltaY, 0, ...
                    'Color', arrowColor, ...
                    'LineWidth', 1.4, ...
                    'MaxHeadSize', 0.22, ...
                    'AutoScale', 'off', ...
                    'PickableParts', 'none');
            end

            for boxIdx = 1:numBoxes
                [textRow, textCol] = boxToGrid(app, boxIdx, gridCols);
                text(app.BoxesAxes, textCol, textRow, string(boxIdx), ...
                    'HorizontalAlignment', 'center', ...
                    'VerticalAlignment', 'middle', ...
                    'FontSize', fontSize, ...
                    'PickableParts', 'none');
            end
            hold(app.BoxesAxes, 'off');
        end

        function handleBoxClick(app, event)
            if isempty(app.ExamplePermutation)
                return;
            end

            numBoxes = currentNumBoxes(app);
            gridCols = ceil(sqrt(numBoxes));
            gridRows = ceil(numBoxes / gridCols);
            point = clickPoint(app, event);

            col = round(point(1));
            row = round(point(2));
            if col < 1 || col > gridCols || row < 1 || row > gridRows
                return;
            end

            boxIdx = (row - 1) * gridCols + col;
            if boxIdx < 1 || boxIdx > numBoxes
                return;
            end

            app.SelectedBox = boxIdx;
            updateBoxGrid(app);
            updatePathDiagram(app);
            app.StatusLabel.Text = sprintf('Showing the path starting from box %d', boxIdx);
        end

        function updatePathDiagram(app)
            cla(app.PathAxes);
            if isempty(app.ExamplePermutation)
                return;
            end

            maxOpens = currentMaxOpens(app);
            cycleNodes = cycleFromStart(app, app.ExamplePermutation, app.SelectedBox);
            cycleLength = numel(cycleNodes);
            boxesPerRow = max(3, min(8, ceil(sqrt(cycleLength))));
            boxWidth = 0.9;
            boxHeight = 0.6;
            xSpacing = 1.35;
            ySpacing = 1.05;
            x = zeros(1, cycleLength);
            y = zeros(1, cycleLength);

            for idx = 1:cycleLength
                row = floor((idx - 1) / boxesPerRow);
                col = mod(idx - 1, boxesPerRow);
                x(idx) = col * xSpacing;
                y(idx) = -row * ySpacing;
            end

            hold(app.PathAxes, 'on');
            for idx = 1:(cycleLength - 1)
                edgeColor = nodeColor(app, idx, maxOpens);
                dx = x(idx + 1) - x(idx);
                dy = y(idx + 1) - y(idx);
                if dx ~= 0 && dy == 0
                    startX = x(idx) + sign(dx) * boxWidth / 2;
                    startY = y(idx);
                    endX = x(idx + 1) - sign(dx) * boxWidth / 2;
                    endY = y(idx + 1);
                    line(app.PathAxes, [startX endX], [startY endY], ...
                        'Color', edgeColor, ...
                        'LineWidth', 1.8);
                elseif dy ~= 0
                    startX = x(idx);
                    startY = y(idx) - sign(dy) * boxHeight / 2;
                    endX = x(idx + 1);
                    endY = y(idx + 1) + sign(dy) * boxHeight / 2;
                    midY = (startY + endY) / 2;
                    line(app.PathAxes, [startX startX], [startY midY], ...
                        'Color', edgeColor, ...
                        'LineWidth', 1.8);
                    line(app.PathAxes, [startX endX], [midY midY], ...
                        'Color', edgeColor, ...
                        'LineWidth', 1.8);
                    line(app.PathAxes, [endX endX], [midY endY], ...
                        'Color', edgeColor, ...
                        'LineWidth', 1.8);
                end
            end

            fontSize = max(7, 12 - floor(cycleLength / 20));
            for idx = 1:cycleLength
                fillColor = [0.72 0.86 0.97];
                edgeColor = [0.16 0.42 0.62];
                if idx == 1
                    fillColor = [0.69 0.88 0.72];
                    edgeColor = [0.29 0.69 0.34];
                elseif idx > maxOpens
                    fillColor = [0.97 0.78 0.72];
                    edgeColor = [0.85 0.33 0.10];
                end

                rectangle(app.PathAxes, ...
                    'Position', [x(idx) - boxWidth / 2, y(idx) - boxHeight / 2, boxWidth, boxHeight], ...
                    'Curvature', [0.08 0.08], ...
                    'FaceColor', fillColor, ...
                    'EdgeColor', edgeColor, ...
                    'LineWidth', 1.2);
                text(app.PathAxes, x(idx), y(idx), ...
                    sprintf('%d', cycleNodes(idx)), ...
                    'HorizontalAlignment', 'center', ...
                    'VerticalAlignment', 'middle', ...
                    'FontSize', fontSize, ...
                    'FontWeight', 'bold', ...
                    'Color', [0.05 0.05 0.05]);
            end
            hold(app.PathAxes, 'off');

            xMin = -0.8;
            xMax = max(x) + 0.8;
            yMin = min(y) - 0.8;
            yMax = 0.8;
            axis(app.PathAxes, [xMin xMax yMin yMax]);
            app.PathAxes.DataAspectRatio = [1 1 1];
            app.PathAxes.XTick = [];
            app.PathAxes.YTick = [];
            app.PathAxes.Box = 'on';
            title(app.PathAxes, sprintf('Path Starting from Box %d', app.SelectedBox));

            if cycleLength <= maxOpens
                subtitle(app.PathAxes, sprintf( ...
                    'Cycle length %d <= %d. The prisoner stops at the last blue node, where the own number is found.', ...
                    cycleLength, maxOpens, app.SelectedBox));
            else
                subtitle(app.PathAxes, sprintf( ...
                    'Cycle length %d > %d. This prisoner follows the arrows shown, then runs out of opens.', ...
                    cycleLength, maxOpens));
            end
        end

        function cycleLengths = permutationCycleLengths(~, permutation)
            numBoxes = numel(permutation);
            visited = false(1, numBoxes);
            cycleLengths = zeros(1, 0);

            for startIdx = 1:numBoxes
                if visited(startIdx)
                    continue;
                end

                current = startIdx;
                lengthCounter = 0;
                while ~visited(current)
                    visited(current) = true;
                    current = permutation(current);
                    lengthCounter = lengthCounter + 1;
                end
                cycleLengths(end + 1) = lengthCounter; %#ok<AGROW>
            end
        end

        function cycleNodes = cycleFromStart(~, permutation, startBox)
            cycleNodes = startBox;
            current = permutation(startBox);

            while current ~= startBox
                cycleNodes(end + 1) = current; %#ok<AGROW>
                current = permutation(current);
            end
        end

        function probability = theoreticalCycleSuccess(app)
            numBoxes = currentNumBoxes(app);
            maxOpens = currentMaxOpens(app);
            longCycleTerms = (maxOpens + 1):numBoxes;
            probability = 1 - sum(1 ./ longCycleTerms);
        end

        function numBoxes = currentNumBoxes(app)
            numBoxes = max(2, round(app.BoxesField.Value));
        end

        function maxOpens = currentMaxOpens(app)
            maxOpens = floor(currentNumBoxes(app) / 2);
        end

        function [row, col] = boxToGrid(~, boxIdx, gridCols)
            row = floor((boxIdx - 1) / gridCols) + 1;
            col = mod(boxIdx - 1, gridCols) + 1;
        end

        function point = clickPoint(app, event)
            if isprop(event, 'IntersectionPoint')
                point = event.IntersectionPoint(1, 1:2);
            else
                currentPoint = app.BoxesAxes.CurrentPoint;
                point = currentPoint(1, 1:2);
            end
        end

        function color = nodeColor(~, idx, maxOpens)
            if idx == 1
                color = [0.29 0.69 0.34];
            elseif idx <= maxOpens
                color = [0.12 0.47 0.71];
            else
                color = [0.85 0.33 0.10];
            end
        end
    end
end
