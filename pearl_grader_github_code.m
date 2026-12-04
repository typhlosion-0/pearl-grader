% NAME:          pearl_grader
% AUTHOR:        Ishita Chauhan
% PURPOSE:       Grades a single pearl from a photo, using the terms of the
%                CIBJO Pearl Guide, for jewelry buyers, sellers and
%                gemology students who want a quick, repeatable first
%                assessment without a trained grader.
% HOW TO USE:    >> pearl_grader
%                1) Load a photo of a singular pearl specimen on a plain dark background;
%                2) Tick the qualities to be evaluated;
%                3) Click 'Go';
%                4) Adjust detection threshold if needed;
%                5) Read the grade card, check for warnings, and save results as an annotated PNG and a CSV.
% INPUTS:        PNG, JPG, TIFF or BMP photos (RGB, grayscale or indexed).
%                Pearl images with a contrasting background: black background for
%                white/light pearls, white background for black pearls.
%                User must also tick the qualities to be measured.
% OUTPUTS:       Grade card on screen; annotated PNG; grade results as a CVS.
% TESTS:         See validation sheet for more detail. Tests cover:
%                Testing shape, lustre, colour and surface quality with known values;
%                If shape classification is independent of orientation;
%                If main object is detected with multiple objects in frame (pearl and non-pearls);
%                If the program gives a warning with invalid uploads;
%                If colour correction is applied accurately and when necessary;
%                Testing famous, unusual pearls from museum archives with known qualities;
%                If detection is successful despite low resolution;
%                If detection is successful despite low contrast;
% RESTRICTIONS:  See validation sheet for more detail. Limitations include:
%                Only 1 side assessed, but grade requires using both hemispheres;
%                Program struggles with low contrast between pearl and background;
%                Program struggles with pearls metalworked into jewellery;
%                Tinted shadows and shadows obscuring object edges change results;
%                Program is highly sensitive to multiple light sources in same frame.
% SOURCES / AI:  AI: Claude Opus 5.5.
%                CIBJO Pearl Commission. (2021). CIBJO guide for classifying natural pearls and cultured pearls. The World Jewellery Confederation (CIBJO). https://cibjo.org/wp-content/uploads/2022/08/CIBJO-Guide-for-Classifying-Natural-Pearls-and-Cultured-Pearls.pdf
%                Herbert F. Johnson Museum of Art, Cornell University. (n.d.). Natural abalone pearl [Object 47930, The Edward Arthur Metzger Gemstone Collection]. Retrieved December 4, 2026, from https://emuseum.cornell.edu/objects/47930/natural-abalone-pearl
%                Herbert F. Johnson Museum of Art, Cornell University. (n.d.). Melo pearl [Object 47926, The Edward Arthur Metzger Gemstone Collection]. Retrieved December 4, 2026, from https://emuseum.cornell.edu/objects/47926/melo-pearl
%                Herbert F. Johnson Museum of Art, Cornell University. (n.d.). Natural lion's paw scallop pearl [Object 47936, The Edward Arthur Metzger Gemstone Collection]. Retrieved December 4, 2026, from https://emuseum.cornell.edu/objects/47936/natural-lions-paw-scallop-pearl
%                Herbert F. Johnson Museum of Art, Cornell University. (n.d.). Natural Pacific clam pearl [Object 47935, The Edward Arthur Metzger Gemstone Collection]. Retrieved December 4, 2026, from https://emuseum.cornell.edu/objects/47935/natural-pacific-clam-pearl
%                Herbert F. Johnson Museum of Art, Cornell University. (n.d.). Rosebud baroque American freshwater pearl [Object 47932, The Edward Arthur Metzger Gemstone Collection]. Retrieved December 4, 2026, from https://emuseum.cornell.edu/objects/47932/rosebud-baroque-american-freshwater-pearl
%                National Museums Scotland. (n.d.). The Abernethy Pearl [Catalogue story, text by R. Walcott; photographs by D. McGlynn]. Retrieved December 4, 2026, from https://www.nms.ac.uk/discover-catalogue/abernethy-pearl
%                Smithsonian Institution, National Museum of Natural History, Department of Mineral Sciences. (n.d.). Pearl [Collection record nmnhmineralsciences_10209992]. Retrieved December 4, 2026, from https://www.si.edu/object/pearl:nmnhmineralsciences_10209992
% MODIFICATION HISTORY:
%       2026-11-24   First version.
%       2026-11-27   Mirror images split off at the neck using watershed; reflections no longer counted as blemishes; blemish slider removed.
%       2026-11-28   Shadows ignored; light background used to correct colour; colours outside the CIBJO palette named by hue.
%       2026-11-29   Pearl taxonomy (estimate for a likely type) added.
%       2026-12-02   Pearl taxonomy removed (decided not to use it in grade card after all).


function pearl_grader

% Checking Image Processing Toolbox is installed
if isempty(ver('images')) || ~license('test', 'image_toolbox')
    error('pearl_grader:toolbox', ['pearl_grader needs the Image Processing Toolbox, ' ...
        'which is not installed or not licensed in this MATLAB. Install it from ' ...
        'Home > Add-Ons > Get Add-Ons ("Image Processing Toolbox").']);
end

% Shared variables
img = [];
isGrey = false;
imgFile = '';
lastDir = pwd;
res = [];
noColour = [0.94 0.94 0.94]; % swatch colour when no colour is shown

%% Creating GUI windows
scr  = get(groot, 'ScreenSize');
figW = min(1250, scr(3) - 60);
figH = min(780, scr(4) - 110);
fig  = uifigure('Name', 'Pearl Grader', 'Position', [(scr(3)-figW)/2, (scr(4)-figH)/2, figW, figH]);
g = uigridlayout(fig, [3 3], 'RowHeight', {40, '1x', 150}, 'ColumnWidth', {'1.5x', 150, '1x'});

top = uigridlayout(g, [1 5], 'Padding', [0 0 0 0], 'ColumnWidth', {120, 80, 120, 70, '1x'});
top.Layout.Row = 1;  top.Layout.Column = [1 3];
uibutton(top, 'Text', 'Load photo...', 'ButtonPushedFcn', @onLoad);
btnGo   = uibutton(top, 'Text', 'Go', 'FontWeight', 'bold', 'Enable', 'off', 'ButtonPushedFcn', @onGo);
btnSave = uibutton(top, 'Text', 'Save results...', 'Enable', 'off', 'ButtonPushedFcn', @onSave);
uibutton(top, 'Text', 'Help', 'ButtonPushedFcn', @onHelp);
lblStatus = uilabel(top, 'Text', 'Load a photo of one pearl on a plain dark background.');

ax = uiaxes(g);  ax.Layout.Row = 2;  ax.Layout.Column = 1;
axis(ax, 'off');  title(ax, 'No photo loaded');

% legend for the marks drawn on the photo
leg = uipanel(g, 'Title', 'Key');
leg.Layout.Row = 2;  leg.Layout.Column = 2;
lg = uigridlayout(leg, [4 2], 'RowHeight', {22, 22, 22, '1x'}, 'ColumnWidth', {22, '1x'});
marks = {[0 0.9 0], 'Outline';  [1 0 0], 'Blemishes';  [1 0.9 0], 'Reflection (+)'};
for k = 1:size(marks, 1)
    uipanel(lg, 'BackgroundColor', marks{k, 1});
    uilabel(lg, 'Text', marks{k, 2});
end

card = uipanel(g, 'Title', 'Grade card');
card.Layout.Row = 2;  card.Layout.Column = 3;
cg = uigridlayout(card, [2 2], 'RowHeight', {'1x', 30}, 'ColumnWidth', {130, '1x'});
txtCard = uitextarea(cg, 'Editable', 'off', 'FontName', 'Courier New', 'FontSize', 13);
txtCard.Layout.Column = [1 2];
uilabel(cg, 'Text', 'Measured colour:');
swatch = uipanel(cg, 'BackgroundColor', noColour);

bot = uigridlayout(g, [1 2], 'Padding', [0 0 0 0], 'ColumnWidth', {'1x', '1.6x'});
bot.Layout.Row = 3;  bot.Layout.Column = [1 3];
eg = uigridlayout(uipanel(bot, 'Title', 'Evaluate'), [2 2]);
cbShape   = uicheckbox(eg, 'Text', 'Shape',           'Value', true);
cbColour  = uicheckbox(eg, 'Text', 'Colour',          'Value', true);
cbLustre  = uicheckbox(eg, 'Text', 'Lustre',          'Value', true);
cbSurface = uicheckbox(eg, 'Text', 'Surface quality', 'Value', true);

ag = uigridlayout(uipanel(bot, 'Title', 'Advanced (change only if the green outline looks wrong)'), [1 3], 'ColumnWidth', {190, '1x', 40});
uilabel(ag, 'Text', 'Detection threshold (colour diff.)');
sldSens = uislider(ag, 'Limits', [3 40], 'Value', 15, 'ValueChangedFcn', @onAdvanced);
lblSens = uilabel(ag, 'Text', '15');

%% Designating callbacks
    function onLoad(~, ~)
        [f, p] = uigetfile({'*.png;*.jpg;*.jpeg;*.tif;*.tiff;*.bmp', 'Images (png, jpg, tif, bmp)'; '*.*', 'All files'}, 'Choose a photo of one pearl', lastDir);
        figure(fig);
        if isequal(f, 0), lblStatus.Text = 'No file chosen.'; return, end
        lastDir = p;
        loadPhoto(fullfile(p, f));
    end

    function loadPhoto(file)
        try
            [I, map] = imread(file);
        catch err
            uialert(fig, sprintf('This file could not be read as an image:\n%s\n\n%s', file, err.message), 'Not an image');
            return
        end
        if ~isempty(map), I = ind2rgb(I, map); end
        I = im2double(I);
        if size(I, 3) == 1, I = repmat(I, [1 1 3]); end
        I = I(:, :, 1:3); % drop alpha / extra channels
        if min(size(I, [1 2])) < 50
            uialert(fig, 'The image is too small (less than 50 pixels).', 'Image too small');
            return
        end
        msg = '';
        s = 1000 / max(size(I, [1 2])); % process at most 1000 px
        if s < 1
            I = imresize(I, s);
            msg = sprintf(' (Reduced to %d x %d px for processing)', size(I, 2), size(I, 1));
        end
        img = min(max(I, 0), 1);
        isGrey = max(abs(img(:,:,1) - img(:,:,2)), [], 'all') < 1/255 && ...
                 max(abs(img(:,:,1) - img(:,:,3)), [], 'all') < 1/255;
        imgFile = file;  res = [];
        [~, name, ext] = fileparts(file);
        showPhoto(img);
        txtCard.Value = {'Tick the factors to evaluate and click Go.'};
        swatch.BackgroundColor = noColour;
        btnGo.Enable = 'on';  btnSave.Enable = 'off';
        lblStatus.Text = ['Loaded ' name ext msg '.'];
    end

    function showPhoto(I)
        % shows I in the axes, titled with the loaded file's name
        [~, name, ext] = fileparts(imgFile);
        imshow(I, 'Parent', ax);
        title(ax, [name ext], 'Interpreter', 'none');
    end

    function onGo(~, ~)
        if isempty(img), return, end
        opts = struct('shape', cbShape.Value, 'colour', cbColour.Value, 'lustre', cbLustre.Value, 'surface', cbSurface.Value);
        if ~any([opts.shape, opts.colour, opts.lustre, opts.surface])
            uialert(fig, 'Tick at least one factor to evaluate.', 'Nothing to do');
            return
        end
        dlg = uiprogressdlg(fig, 'Title', 'Pearl Grader', 'Message', 'Grading the pearl...', 'Indeterminate', 'on');
        try
            res = gradePearl(img, isGrey, sldSens.Value, opts);
        catch err
            close(dlg);
            res = [];  btnSave.Enable = 'off'; % never save or show old grades
            showPhoto(img);
            txtCard.Value = {'NO GRADE', '', err.message};  swatch.BackgroundColor = noColour;
            uialert(fig, ['Unexpected error: ' err.message], 'Error');
            return
        end
        close(dlg);
        [~, name, ext] = fileparts(imgFile);
        if ~res.ok
            showPhoto(img);
            txtCard.Value = {'NO GRADE', '', res.msg};
            swatch.BackgroundColor = noColour;
            btnSave.Enable = 'off';
            lblStatus.Text = 'No pearl graded: see the grade card.';
            uialert(fig, res.msg, 'No pearl found');
            return
        end
        showPhoto(res.annotated);
        txtCard.Value = gradeCardText(res, [name ext])';
        if isfield(res, 'colour') && ~isempty(res.colour.rgb)
            swatch.BackgroundColor = res.colour.rgb;
        else
            swatch.BackgroundColor = noColour;
        end
        btnSave.Enable = 'on';
        if isempty(res.warnings) % warnings go in the status line
            lblStatus.Text = 'Graded.';
        else
            lblStatus.Text = ['Graded. Note: ' strjoin(res.warnings, '  ')];
        end
    end

    function onAdvanced(~, ~)
        sldSens.Value = round(sldSens.Value); % whole numbers: reproducible
        lblSens.Text = sprintf('%.0f', sldSens.Value);
        if ~isempty(res), onGo(); end % update the grades at once
    end

    function onSave(~, ~)
        if isempty(res) || ~res.ok, return, end
        [p0, name] = fileparts(imgFile);
        [f, p] = uiputfile({'*.png', 'PNG image (*.png)'}, 'Save the annotated photo', fullfile(p0, [name '_graded.png']));
        figure(fig);
        if isequal(f, 0), return, end
        out = fullfile(p, f);
        if strcmpi(out, imgFile)
            uialert(fig, 'Please choose a new file name: the original photo is kept unchanged.', 'Same file');
            return
        end
        [~, base] = fileparts(out);
        try
            imwrite(res.annotated, out);
            writetable(cell2table(res.table, 'VariableNames', {'Factor', 'Grade', 'Measurement'}), fullfile(p, [base '.csv']));
        catch err
            uialert(fig, ['Could not save: ' err.message], 'Save failed');
            return
        end
        lblStatus.Text = ['Saved ' f ' and ' base '.csv'];
    end

% Help function as a pop up
    function onHelp(~, ~)
        uialert(fig, {
            'PEARL GRADER - grades one pearl from one photo.'
            ''
            'Only ONE pearl in the middle, on a plain DARK background (black'
            '   cloth or paper); for dark pearls use a LIGHT background. Light it'
            '   with ONE small lamp so there is one clear reflection.'
            '   On a white or grey background the colours are corrected for the'
            '   colour of the light; on a black background they are not.'
            ''
            'SHAPE: Round (dimensions differ by <= 5%), Partial-round (5-15%),'
            '   Oval, Drop (one end narrower) or Baroque (irregular).'
            'COLOUR: nearest body colour of the CIBJO palette, or a plain colour'
            '   name if none is close (overtone and orient are not assessed).'
            'LUSTRE: strength and sharpness of the lamp''s reflection:'
            '   Excellent, Good, Fair or Dull.'
            'SURFACE: small dark spots as % of the pearl''s area: Clean (< 0.5%),'
            '   Lightly (< 2%), Moderately (< 5%) or Heavily blemished. Long dark'
            '   lines and dark areas beside the lamp''s reflection are treated as'
            '   reflections, not blemishes.'
            ''
            'Check the marks on the photo. If the green outline is wrong, move'
            'the detection threshold (lower = more of the photo counts as pearl).'
            'A mirror image of the pearl below it is found and ignored.'
            ''
            'These are estimates from one side of the pearl, not a lab grade.'
            'Lustre and colour depend on the lighting: compare only photos'
            'taken in the same setup.'}, 'Help', 'Icon', 'info');
    end
end

%% Image analysis

% Detecting pearl and measuring ticked factors
function res = gradePearl(I, isGrey, sens, opts)  % difference in dimensions (CIBJO: round <= 5%)
ROUND_MAX = 5;
PARTIAL_MAX = 15;
DROP_TAPER = 0.15;
BAROQUE_SOL = 0.96; % design choices, see the validation sheet
DULL_H = 0.15;
FAIR_H = 0.45;
SHARP_R = 0.05; % lustre (calibrated on synthetic pearls)
SURF_LIMITS = [0.5 2 5]; % % area: clean / lightly / moderately / heavily
SPOT_DARK = 8; % a spot is >= 8 L* units darker than around it

res = struct('ok', false, 'msg', '', 'warnings', {{}}, 'table', {cell(0, 3)});
[h, w, ~] = size(I);
lab = rgb2lab(I);  L = lab(:, :, 1);

% background colour from a strip around the photo's edges
band = max(3, round(0.03 * min(h, w))); % strip width (px)
edgeMask = false(h, w);
edgeMask([1:band, h-band+1:h], :) = true;  edgeMask(:, [1:band, w-band+1:w]) = true;
labList = reshape(lab, [], 3);
bg = median(labList(edgeMask(:), :), 1);
d = lab - reshape(bg, 1, 1, 3);
dL = d(:, :, 1);  dL(dL < 0) = 0.4 * dL(dL < 0); % darker than the background counts
dE = sqrt(dL.^2 + d(:, :, 2).^2 + d(:, :, 3).^2); % less, so gray shadows are ignored

% finding objects, objects = pixels clearly different from the background
m = imopen(dE > sens, strel('disk', 2));
m = imfill(imclose(m, strel('disk', 5)), 'holes');
minArea = round(0.002 * h * w);
m = bwareaopen(m, minArea);
cc = bwconncomp(m);
m = false(h, w);
for k = 1:cc.NumObjects % remove thin attachments (shadows)
    idx = cc.PixelIdxList{k};
    obj = false(h, w);  obj(idx) = true;
    r = max(1, round(0.04 * sqrt(4 * numel(idx) / pi))); % 4% of the object's diameter
    m = m | imopen(obj, strel('disk', r));
end
m = bwareaopen(m, minArea);

% splitting touching objects - for when multiple pearls are in frame
cc = bwconncomp(m);
parts = zeros(h, w);  n = 0;
for k = 1:cc.NumObjects
    obj = false(h, w);  obj(cc.PixelIdxList{k}) = true;
    depth = 0.04 * sqrt(4 * nnz(obj) / pi); % ignore necks shallower than this
    ws = watershed(imhmin(-bwdist(~obj), depth));
    ws(~obj) = 0;
    for j = 1:max(ws(:))
        if nnz(ws == j) >= minArea, n = n + 1;  parts(ws == j) = n; end
    end
end
if n == 0
    res.msg = ['No pearl found. Use a plain background that contrasts with the pearl, or lower the detection threshold (Advanced).'];
    return
end

% Identifying pearl
st = regionprops(parts, 'Area', 'EquivDiameter');
medL = arrayfun(@(k) median(L(parts == k)), 1:n);
cand = find(medL >= 0.5 * max(medL));
[~, best] = max([st(cand).Area]);  kp = cand(best);
if numel(cand) > 1
    res.warnings{end+1} = sprintf(['More than one object found (%d): grading the largest. Photograph one pearl at a time.'], numel(cand));
end
if n > numel(cand)
    res.warnings{end+1} = sprintf(['%d darker object(s) ignored (probably the pearl''s reflection or shadow).'], n - numel(cand));
end
mask = parts == kp;
D = st(kp).EquivDiameter; % pearl size in pixels
if any(mask([1 end], :), 'all') || any(mask(:, [1 end]), 'all')
    res.warnings{end+1} = 'The pearl touches the edge of the photo: its shape may be wrong.';
end
if median(L(mask)) > 95
    res.msg = ['Only a bright reflection was found, not the whole pearl. Dark pearls ' ...
        'need a light background.'];
    return
end
if median(dE(mask)) < 25
    res.warnings{end+1} = ['Low contrast between pearl and background: the outline may ' ...
        'be incomplete (use a light background for dark pearls).'];
end
res.ok = true;

% SHAPE
if opts.shape
    sp = regionprops(mask, 'MaxFeretProperties', 'MinFeretProperties', 'Solidity');
    diffPct = 100 * (sp.MaxFeretDiameter - sp.MinFeretDiameter) / sp.MinFeretDiameter;
    taper = endTaper(mask);
    if sp.Solidity < BAROQUE_SOL, cls = 'Baroque';
    elseif diffPct <= ROUND_MAX, cls = 'Round';
    elseif taper > DROP_TAPER, cls = 'Drop';
    elseif diffPct <= PARTIAL_MAX, cls = 'Partial-round';
    else, cls = 'Oval';
    end
    res.shape = struct('class', cls);
    res.table(end+1, :) = {'Shape', cls, sprintf(['difference in dimensions %.1f%%, ' ...
        'taper %.2f, solidity %.3f'], diffPct, taper, sp.Solidity)};
end

% COLOUR
if opts.colour
    res.colour = struct('name', 'not assessed', 'lab', [], 'rgb', [], 'ref', 'none');
    if isGrey
        res.warnings{end+1} = 'Greyscale photo: colour not assessed.';
    else
        % a light background is assumed to be white or gray: any tint it has comes from the lamp, so it is removed from the whole photo
        gains = [1 1 1];
        res.colour.ref = 'none (dark background)';
        if bg(1) > 50
            rgbList = reshape(I, [], 3);
            bgRGB = max(median(rgbList(edgeMask(:), :), 1), 0.05);
            if bg(1) > 80
                gains = 0.95 ./ bgRGB;  res.colour.ref = 'white background';
            else
                gains = mean(bgRGB) ./ bgRGB;  res.colour.ref = 'grey background'; % balance only
            end
        end
        labW = rgb2lab(min(I .* reshape(gains, 1, 1, 3), 1));
        inner = imerode(mask, strel('disk', max(1, round(0.075 * D))));
        if nnz(inner) < 50, inner = mask; end
        labIn = reshape(labW, [], 3);  labIn = labIn(inner(:), :);
        v = labIn(:, 1); % ignore reflection and dark spots:
        sel = v >= pct(v, 10) & v <= pct(v, 90); % keep the middle 80% of lightness
        col = median(labIn(sel, :), 1);
        [names, refLab] = cibjoColours();
        [dE0, iNear] = min(sqrt(sum((refLab - col).^2, 2))); % nearest palette colour
        if dE0 > 10 % no palette colour is close
            res.colour.name = [hueName(col) ' (outside the CIBJO palette)'];
        else
            res.colour.name = names{iNear};
        end
        res.colour.lab = col;
        res.colour.rgb = min(max(lab2rgb(col), 0), 1);
        res.table(end+1, :) = {'Colour', res.colour.name, sprintf(['L*a*b* = %.1f %.1f %.1f, ' ...
            'dE %.1f to nearest; colour correction: %s'], col, dE0, res.colour.ref)};
    end
end

% Finding light reflection
if opts.lustre || opts.surface
    Ls = imgaussfilt(L, 1);
    inL = imerode(mask, strel('disk', max(1, round(0.12 * D))));
    if nnz(inL) < 20, inL = mask; end % very small pearl
    Lc = imclose(Ls, strel('disk', max(1, round(D / 20)))); % fill small dark spots first
    th = imtophat(Lc, strel('disk', max(2, round(D / 8)))); % reflection minus shading
    A = pct(th(inL), 99.5); % reflection height (L*)
end

% LUSTRE
if opts.lustre
    body = median(Ls(inL));
    H = A / max(100 - body, 1); % share of the headroom reached
    thIn = th;  thIn(~inL) = -Inf;
    [~, iMax] = max(thIn(:));
    lbl = bwlabel(th >= 0.5 * A & inL);
    comp = lbl == lbl(iMax) & lbl(iMax) > 0;
    edgePx = comp & ~imerode(comp, strel('disk', 1)) & imerode(inL, strel('disk', 2));
    G = imgradient(th, 'central');
    if nnz(edgePx) > 0 && A > 0.5
        edgeW = (A / mean(G(edgePx))) / D; % edge width / diameter
    else
        edgeW = Inf;
    end
    if H < DULL_H
        grade = 'Dull';
        res.warnings{end+1} = ['No clear reflection of a light source: lustre is judged best under one small lamp (diffuse light makes every pearl look dull).'];
    elseif H < FAIR_H, grade = 'Fair';
    elseif edgeW <= SHARP_R, grade = 'Excellent';
    else, grade = 'Good';
    end
    if mean(Ls(inL) >= 99) > 0.05 || body > 88
        res.warnings{end+1} = 'The pearl looks overexposed: lustre may be wrong (use less light).';
    end
    [yh, xh] = ind2sub(size(th), iMax);
    res.lustre = struct('grade', grade, 'strength', H, 'xy', [xh yh]);
    res.table(end+1, :) = {'Lustre', grade, sprintf(['reflection strength %.2f (bright >= %.2f), ' ...
        'edge width %.1f%% of diameter (sharp <= %.0f%%)'], H, FAIR_H, 100 * edgeW, 100 * SHARP_R)};
end

% SURFACE (blemishes)
spots = false(h, w);
if opts.surface
    inS = imerode(mask, strel('disk', max(1, round(0.06 * D))));
    bh = imbothat(L, strel('disk', max(2, round(D / 12))));
    dark = bwareaopen(bh > SPOT_DARK & inS, 4);
    nearRefl = false(h, w); % around the lamp's reflection
    if A > 2, nearRefl = imdilate(th >= 0.5 * A & mask, strel('disk', max(1, round(0.05 * D)))); end
    blobs = regionprops(dark, 'Area', 'MajorAxisLength', 'MinorAxisLength', 'PixelIdxList');
    for k = 1:numel(blobs)
        idx = blobs(k).PixelIdxList;
        isLine  = blobs(k).MajorAxisLength > 3 * max(blobs(k).MinorAxisLength, 1); % long, thin
        isLarge = blobs(k).Area > pi * (0.08 * D)^2; % a dark area
        if ~isLine && ~isLarge && mean(nearRefl(idx)) <= 0.5
            spots(idx) = true; % reflections are not blemishes
        end
    end
    blemPct = 100 * nnz(spots) / nnz(mask);
    grades = {'Clean', 'Lightly blemished', 'Moderately blemished', 'Heavily blemished'};
    grade = grades{1 + sum(blemPct >= SURF_LIMITS)};
    res.surface = struct('grade', grade, 'percent', blemPct, 'nSpots', max(bwlabel(spots), [], 'all'));
    res.table(end+1, :) = {'Surface', grade, sprintf('%.2f%% of the area blemished, %d spot(s)', ...
        blemPct, res.surface.nSpots)};
end

% annotated photo: outline (green), blemishes (red), reflection (yellow +)
res.annotated = annotate(I, mask, spots, opts, res, D);
end

function t = endTaper(mask)
% Relative difference between the widths near the two ends of the long axis
% (0 for ovals, larger for drops).
[yy, xx] = find(mask);
x = xx - mean(xx);  y = yy - mean(yy);
[V, E] = eig(cov([x y]));
[~, k] = max(diag(E));  v = V(:, k); % direction of the long axis
along  = x * v(1) + y * v(2);
across = -x * v(2) + y * v(1);
bin = discretize(along, linspace(min(along), max(along), 21));
wid = zeros(20, 1);
for b = 1:20
    u = across(bin == b);
    if ~isempty(u), wid(b) = max(u) - min(u); end
end
w1 = mean(wid(5:6));  w2 = mean(wid(15:16)); % widths at 20-30% and 70-80%
t = abs(w1 - w2) / max(w1, w2);
end

function out = annotate(I, mask, spots, opts, res, D)
t = max(1, round(D / 250)); % line thickness
paint = @(img, m, c) img .* ~m + reshape(c, 1, 1, 3) .* m; % colour the pixels in m
out = paint(I, imdilate(bwperim(mask), strel('disk', t)), [0 0.9 0]);
if opts.surface, out = paint(out, spots, [1 0 0]); end
if opts.lustre
    c = res.lustre.xy;  n = max(4, round(0.06 * D)); % centre and arm length of the +
    marker = false(size(mask));
    marker(max(1, c(2)-t):min(end, c(2)+t), max(1, c(1)-n):min(end, c(1)+n)) = true;
    marker(max(1, c(2)-n):min(end, c(2)+n), max(1, c(1)-t):min(end, c(1)+t)) = true;
    out = paint(out, marker, [1 0.9 0]);
end
end

function txt = gradeCardText(res, fileName)
% The four qualities, then the note and any warnings.
txt = {['Photo: ' fileName], ''};
if isfield(res, 'shape')
    txt = [txt, {sprintf('SHAPE     %s', res.shape.class), ''}];
end
if isfield(res, 'colour')
    c = res.colour;
    if isempty(c.lab)
        txt = [txt, {'COLOUR    not assessed', ''}];
    else
        txt = [txt, {sprintf('COLOUR    %s', c.name), ...
            sprintf('  colour correction: %s', c.ref), ''}];
    end
end
if isfield(res, 'lustre')
    txt = [txt, {sprintf('LUSTRE    %s', res.lustre.grade), ...
        sprintf('  reflection strength %.2f', res.lustre.strength), ''}];
end
if isfield(res, 'surface')
    u = res.surface;
    txt = [txt, {sprintf('SURFACE   %s', u.grade), ...
        sprintf('  %.2f%% of the area, %d spot(s)', u.percent, u.nSpots), ''}];
end
txt = [txt, {'NOTE:', '  Estimate, not a laboratory grade.'}];
if ~isempty(res.warnings)
    txt = [txt, {'', 'WARNING:'}, strcat({'  - '}, res.warnings)];
end
end

function name = hueName(lab)
% Plain colour name from L*a*b* (for colours outside the CIBJO palette).
C = hypot(lab(2), lab(3));  h = mod(atan2d(lab(3), lab(2)), 360); % chroma, hue angle
if C < 8
    greys = {'black', 'dark grey', 'grey', 'light grey', 'white'};
    name = greys{1 + sum(lab(1) > [20 40 60 80])};
    return
end
hues = {'pink', 'red', 'orange', 'yellow', 'green', 'blue', 'purple', 'pink'};
name = hues{1 + sum(h >= [25 50 75 105 190 290 330])};
if ismember(name, {'red', 'orange', 'yellow'}) && lab(1) < 45
    name = 'brown';
elseif lab(1) > 75
    name = ['light ' name];
elseif lab(1) < 35
    name = ['dark ' name];
end
end

function p = pct(v, q)
% q-th percentile of v (linear interpolation)
v = sort(v(:));  n = numel(v);
if n == 0, p = NaN; return, end
x = 1 + (n - 1) * q / 100;
lo = floor(x);  hi = min(lo + 1, n);
p = v(lo) + (x - lo) * (v(hi) - v(lo));
end

function [names, labRef] = cibjoColours()
% Body colours of the CIBJO palettes (pages 24-25): median L*a*b* of each palette pearl, measured without its reflection and outer edge.
C = {
    'Golden',                66.8,  7.5, 37.8
    'Yellow',                68.6,  2.1, 33.6
    'Light yellow',          72.4,  5.4, 29.6
    'Cream',                 72.1,  1.8, 12.6
    'Light cream',           78.4, -0.5,  6.3
    'White',                 84.7, -0.2,  2.8
    'Pinkish cream',         63.0,  5.5,  9.6
    'Light pinkish cream',   67.5,  5.0,  8.6
    'Pinkish white',         76.9,  2.4,  2.6
    'Greenish yellow',       69.1, -3.9, 17.1
    'Light greenish yellow', 70.5, -1.1, 20.0
    'Silver white',          78.0, -0.6,  3.9
    'Brownish yellow',       54.5, 12.1, 26.4
    'Light brownish yellow', 61.2,  7.1, 21.4
    'Brownish cream',        69.8,  7.8, 14.1
    'Purplish cream',        59.8,  1.9,  2.0
    'Light purplish cream',  66.1,  4.8,  7.7
    'Black',                  4.5,  1.3, -2.6
    'Dark grey',             18.7,  2.4, -7.3
    'Silver',                56.9, -1.9, -2.3
    'Light silver',          59.2,  1.4, -4.0
    'Purplish grey',         52.0,  0.0, -5.2
    'Purplish silver',       55.4,  3.5, -3.6
    'Pinkish grey',          66.6,  2.0,  4.7
    'Pinkish silver',        69.4,  1.4,  4.0
    'Purple',                46.4,  6.9, -7.3
    'Blue',                  53.8,  0.9, -9.9
    'Brown',                 34.1,  9.0, 12.5
    'Light brown',           38.9,  5.0, 13.3
    'Red',                   17.4, 17.7, 18.6
    'Pink',                  72.2,  6.9,  3.7};
names = C(:, 1);
labRef = cell2mat(C(:, 2:4));
end