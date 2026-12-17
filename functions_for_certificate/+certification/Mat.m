classdef Mat
    %MAT 共通分母を持つ厳密整数行列。決定的な積にdouble演算を使わない。
    % Symbolic Math Toolboxはここで整数演算器として用いる。
    properties
        a
        d
    end
    methods
        function obj=Mat(a,d)
            if nargin<2

                d=sym(1);
            end
            obj.a=sym(a);
            obj.d=sym(d);
            assert(isAlways(obj.d>0));
        end
        function out=plus(x,y)
            denominator=lcm(x.d,y.d);
            out=certification.Mat(x.a*(denominator/x.d)+y.a*(denominator/y.d),denominator);
        end
        function out=uminus(x)
            out=certification.Mat(-x.a,x.d);
        end
        function out=minus(x,y)
            out=x+(-y);
        end
        function out=mtimes(x,y)
            out=certification.Mat(x.a*y.a,x.d*y.d);
        end
        function out=transpose(x)
            out=certification.Mat(x.a.',x.d);
        end
        function out=ctranspose(x)
            out=transpose(x);
        end
        function out=scale(x,value)
            [n,d]=numden(certification.f(value));
            out=certification.Mat(x.a*n,x.d*d);
        end
        function out=sub(x,rows,columns)
            if nargin<3

                columns=1:size(x.a,2);
            end
            out=certification.Mat(x.a(rows,columns),x.d);
        end
        function out=reduced(x)
            divisor=x.d;
            entries=x.a(:);
            for k=1:numel(entries)
                divisor=gcd(divisor,entries(k));
                if isAlways(divisor==1)

                    break;
                end
            end
            out=certification.Mat(x.a/divisor,x.d/divisor);
        end
        function upper=norm(x)
            squared=sum(x.a(:).^2)/x.d^2;
            upper=certification.sqrt_up(squared);
        end
        function upper=op(x)
            squared=sum(x.a(:).^2);
            product=max(sum(abs(x.a),2))*max(sum(abs(x.a),1));
            upper=certification.sqrt_up(min(squared,product)/x.d^2);
        end
        function value=exact(x)
            value=x.a/x.d;
        end
    end
    methods(Static)
        function x=fromDouble(value)
            q=sym(full(value),'f');
            [n,d]=numden(q);
            common=max(d(:)); % binary64から得た分母は全て2の冪。
            x=certification.Mat(n.*(common./d),common);
        end
        function x=fromSym(value)
            [n,d]=numden(value);
            common=sym(1);
            for k=1:numel(d)

                common=lcm(common,d(k));
            end
            x=certification.Mat(n.*(common./d),common);
        end
        function x=eye(n)
            x=certification.Mat(sym(eye(n)));
        end
        function x=zeros(n,m)
            x=certification.Mat(sym(zeros(n,m)));
        end
        function x=stack(items,dimension)
            if nargin<2

                dimension=1;
            end
            common=sym(1);
            for k=1:numel(items)

                common=lcm(common,items{k}.d);
            end
            arrays=cell(size(items));
            for k=1:numel(items)

                arrays{k}=items{k}.a*(common/items{k}.d);
            end
            x=certification.Mat(cat(dimension,arrays{:}),common);
        end
    end
end
