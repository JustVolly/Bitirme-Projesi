function v = local_to_vec(sig, t)

t = t(:);

if isa(sig,'timeseries')
    tt = sig.Time(:);
    dd = sig.Data(:);

    % tek nokta gelirse interp1 patlar -> sabit kabul et
    if numel(tt) < 2
        v = dd(1) * ones(size(t));
        return;
    end

    v = interp1(tt, dd, t, 'linear', 'extrap');
else
    v = sig(:);
    if numel(v) < numel(t)
        v(end+1:numel(t),1) = v(end);
    else
        v = v(1:numel(t));
    end
end

v = fillmissing(v,'constant',0);

end