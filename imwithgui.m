function imwithgui

    % FIGURE 
    hFig = figure('Name','imwithgui', ...
                  'NumberTitle','off', ...
                  'MenuBar','none', ...
                  'Position',[400 200 700 400], ...
                  'Resize','off', ...
                  'Color',[0.94 0.94 0.94]); % default MATLAB gray

    % store images 
    handles.original = [];
    handles.current  = [];
    guidata(hFig,handles);

    % PANELS

    % Basic Operation panel (top-left)
    p1 = uipanel('Parent',hFig, ...
                 'Title','Basic Operation', ...
                 'FontWeight','bold', ...
                 'Position',[0.03 0.48 0.30 0.47]); % [x y w h] in normalized units

    % Advance Operation panel (bottom, spanning full width)
    p2 = uipanel('Parent',hFig, ...
                 'Title','Advance Operation', ...
                 'FontWeight','bold', ...
                 'Position',[0.03 0.05 0.94 0.30]);

    % Axes for displaying the image (right side)
    ax = axes('Parent',hFig, ...
              'Units','normalized', ...
              'Position',[0.38 0.48 0.57 0.47]); % similar to screenshot
    axis(ax,'off');
    title(ax,'No Image');

    % Save the axes handle to figure guidata 
    handles.ax = ax;
    guidata(hFig,handles);

    % BUTTONS IN BASIC OPERATION PANEL 
   
    % Upload Image 
    uicontrol('Parent',p1, 'Style','pushbutton', 'String','Upload Image', ...
        'Units','normalized', 'Position',[0.10 0.70 0.80 0.18], ...
        'FontWeight','bold', 'BackgroundColor',[0.2 0.8 0.2], 'ForegroundColor',[1 1 1], ... 
        'Callback',@(src,evt)cbUpload(hFig));

    % RGB to Gray (dark gray)
    uicontrol('Parent',p1, 'Style','pushbutton', 'String','RGB to Gray', ...
        'Units','normalized', 'Position',[0.10 0.48 0.80 0.18], ...
        'FontWeight','bold', 'BackgroundColor',[0.3 0.3 0.3], 'ForegroundColor',[1 1 1], ...
        'Callback',@(src,evt)cbGray(hFig));

    % Convert to Binary Image (white)
    uicontrol('Parent',p1, 'Style','pushbutton', 'String','Convert to Binary Image', ...
        'Units','normalized', 'Position',[0.10 0.26 0.80 0.18], ...
        'BackgroundColor',[1 1 1],'ForegroundColor',[0 0 0], ...
        'Callback',@(src,evt)cbBinary(hFig));

    % RESET (cyan)
    uicontrol('Parent',p1, 'Style','pushbutton', 'String','RESET', ...
        'Units','normalized', 'Position',[0.10 0.04 0.80 0.18], ...
        'FontWeight','bold', 'BackgroundColor',[0 1 1],'ForegroundColor',[1 1 1], ...
        'Callback',@(src,evt)cbReset(hFig));

    % BUTTONS IN ADVANCE OPERATION PANEL

    uicontrol('Parent',p2, 'Style','pushbutton', 'String','Histogram', ...
        'Units','normalized', 'Position',[0.05 0.25 0.20 0.45], ...
        'BackgroundColor',[0.8 0.7 0.9],'ForegroundColor',[0 0 0], ...
        'Callback',@(src,evt)cbHist(hFig));

    uicontrol('Parent',p2, 'Style','pushbutton', 'String','Complement Image', ...
        'Units','normalized', 'Position',[0.40 0.25 0.20 0.45], ...
        'BackgroundColor',[0.8 0.7 0.9],'ForegroundColor',[0 0 0], ...
        'Callback',@(src,evt)cbComplement(hFig));

    uicontrol('Parent',p2, 'Style','pushbutton', 'String','Edge Detection', ...
        'Units','normalized', 'Position',[0.75 0.25 0.20 0.45], ...
        'BackgroundColor',[0.8 0.7 0.9],'ForegroundColor',[0 0 0],  ...
        'Callback',@(src,evt)cbEdge(hFig));


    % CALLBACKS

    function cbUpload(fig)
        [f,p] = uigetfile({'*.jpg;*.jpeg;*.png;*.bmp'}, 'Select an Image');
        if isequal(f,0); return; end
        I = imread(fullfile(p,f));

        % store both original and current
        h = guidata(fig);
        h.original = I;
        h.current  = I;
        guidata(fig,h);

        % display
        axes(h.ax); 
        imshowSafe(I);
        title(h.ax,'Original Image');
    end

    function cbGray(fig)
        h = guidata(fig);
        if emptyCheck(h); return; end

        I = h.current;
        Igray = toGray(I); % manual grayscale

        h.current = Igray;
        guidata(fig,h);

        axes(h.ax);
        imshowSafe(Igray);
        title(h.ax,'Gray Image');
    end

    function cbBinary(fig)
        h = guidata(fig);
        if emptyCheck(h); return; end

        I = h.current;
        Igray = toGray(I);

        % manual threshold using mean intensity

        IgrayDouble = double(Igray);
        T = mean(IgrayDouble(:)); % simple global threshold
        BW = IgrayDouble > T;
        BW = uint8(BW)*255; % make it look like black/white image

        h.current = BW;
        guidata(fig,h);

        axes(h.ax);
        imshowSafe(BW);
        title(h.ax,'Binary Image');
    end

    function cbReset(fig)
        h = guidata(fig);
        if isempty(h.original); return; end

        h.current = h.original;
        guidata(fig,h);

        axes(h.ax);
        imshowSafe(h.original);
        title(h.ax,'Original Image');
    end

   function cbHist(fig)
    h = guidata(fig);
    if emptyCheck(h); return; end

    I = h.current;
    G = toGray(I); % convert to grayscale

    % Convert to uint8
    if ~isa(G,'uint8')
        G = uint8(G);
    end

    % Create figure with white background for visibility
    f = figure('Name','Histogram','NumberTitle','off','Color',[1 1 1]);

    uniqueVals = unique(G(:));
    if numel(uniqueVals) <= 2 && all(ismember(uniqueVals,[0 255]))
        % Binary histogram 
        numBlack = sum(G(:)==0);
        numWhite = sum(G(:)==255);
        bar([0 1],[numBlack numWhite],'FaceColor',[0.4 0 0.6]); % purple bars
        set(gca,'XTick',[0 1],'XTickLabel',{'Black (0)','White (255)'});
        ylabel('Count');
        title('Binary Image Histogram (Black vs White)');
        grid on;
    else
        %  Normal grayscale histogram 
        counts = zeros(256,1);
        vals = double(G(:))+1;
        for k = 1:numel(vals)
            counts(vals(k)) = counts(vals(k)) + 1;
        end
        bar(0:255, counts,'FaceColor',[0.3 0.3 0.9]); % blue bars
        xlim([0 255]);
        xlabel('Intensity');
        ylabel('Count');
        title('Image Histogram');
        grid on;
    end
end


    function cbComplement(fig)
        h = guidata(fig);
        if emptyCheck(h); return; end

        I = h.current;
        Icomp = complementManual(I);

        h.current = Icomp;
        guidata(fig,h);

        axes(h.ax);
        imshowSafe(Icomp);
        title(h.ax,'Complement Image');
    end

    function cbEdge(fig)
        h = guidata(fig);
        if emptyCheck(h); return; end

        I = h.current;
        G = toGray(I);
        E = sobelEdge(G);

        h.current = uint8(E*255);
        guidata(fig,h);

        axes(h.ax);
        imshowSafe(h.current);
        title(h.ax,'Edge Detection (Sobel manual)');
    end

    % HELPER FUNCTIONS

    function tf = emptyCheck(h)
        % Check if we already uploaded an image
        if ~isfield(h,'current') || isempty(h.current)
            warndlg('Upload an image first','Warning');
            tf = true;
        else
            tf = false;
        end
    end

    function G = toGray(I)
        % Convert RGB or already-gray image to grayscale manually
        % Using standard luminance weights

        if ndims(I)==3
            I = double(I);
            R = I(:,:,1);
            Gg = I(:,:,2);
            B = I(:,:,3);
            G = 0.2989*R + 0.5870*Gg + 0.1140*B;
            G = uint8(round(G));
        else
            % assume already grayscale
            if ~isa(I,'uint8')
                % normalize to [0,255]
                temp = double(I);
                temp = temp - min(temp(:));
                if max(temp(:))>0
                    temp = temp ./ max(temp(:));
                end
                G = uint8(round(temp*255));
            else
                G = I;
            end
        end
    end

    function Ishow = complementManual(I)
        % Manual image complement without toolbox
        if isa(I,'uint8')
            Ishow = 255 - I;
        else
            % convert to double [0..1] then invert, then back to uint8
            Id = double(I);
            Id = Id - min(Id(:));
            if max(Id(:))>0
                Id = Id ./ max(Id(:));
            end
            Ishow = uint8(round((1-Id)*255));
        end
    end

    function E = sobelEdge(G)
        % Manual Sobel magnitude
        G = toGray(G);
        G = double(G);

        % Sobel kernels
        Kx = [ -1 0 1;
               -2 0 2;
               -1 0 1 ];
        Ky = [ -1 -2 -1;
                0  0  0;
                1  2  1 ];

        % Convolution (no toolbox)
        [hgt,wd] = size(G);
        Gx = zeros(hgt,wd);
        Gy = zeros(hgt,wd);

        for r = 2:hgt-1
            for c = 2:wd-1
                patch = G(r-1:r+1, c-1:c+1);
                Gx(r,c) = sum(sum(patch .* Kx));
                Gy(r,c) = sum(sum(patch .* Ky));
            end
        end

        M = sqrt(Gx.^2 + Gy.^2); % gradient magnitude

        % normalize to [0,1] for display
        M = M ./ max(M(:)+eps);
        E = M;
    end

    function imshowSafe(I)

        % Display image without relying on imshow from toolbox
        imagesc(I);
        colormap(gray(256)); % if RGB, imagesc will still show RGB colors
        axis image off;
    end

end
