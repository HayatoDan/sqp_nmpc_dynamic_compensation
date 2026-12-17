function o=animation_options
    %ANIMATION_OPTIONS 保存物理量は無倍率。AngleGainは描画の棒だけを拡大する。
    o=struct('CaseId','P01','Designs',{{}},'FrameRate',30,'PlaybackSpeed',1, ...
        'TimeWindow',[],'Width',1280,'Height',720,'Visible','off','Quality',90,'AngleGain',1,'OutputRoot','');
end
