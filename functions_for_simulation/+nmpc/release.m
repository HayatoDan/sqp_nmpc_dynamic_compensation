function [w,d,released]=release(packet,t)
    %RELEASE 次の境界でだけterminal warmとpending方向を公開する。
    % 中途時刻なら前回のwと旧heldをそのまま返す。theory4(52),(53)。
    assert(isscalar(t)&&isfinite(t)&&t>=packet.sampleTime&&t<=packet.releaseTime,'nmpc:Timing','Outside packet lifetime');
    released=t==packet.releaseTime;
    if released

        w=packet.warmPending;
        d=packet.directionPending;
    else

        w=packet.warmInput;
        d=packet.heldInput;
    end
end
