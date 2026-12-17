function require_symbolic(available)
    %REQUIRE_SYMBOLIC 検証不能な場合は明示的に停止。引数falseはtests専用。
    if nargin<1
        available=license('test','Symbolic_Toolbox');
    end
    assert(available,'portable:MissingSymbolic','Exact source-certificate generation/verification requires Symbolic Math Toolbox. Simulation does not.');
end
