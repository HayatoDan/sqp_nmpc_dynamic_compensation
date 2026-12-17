function D=dimensions(N)
    %DIMENSIONS このモデルは状態2、入力1。NLP/ADMM/全拡大次元をNから導く。
    % 状態2・入力1はモデルの定義。派生するQP次元を式で導く。
    D.nx=2;
    D.nu=1;
    D.n=D.nx*(N+1)+D.nu*N;
    D.e=D.nx*(N+1);
    D.g=2*D.n;
    D.p=D.n+D.g+D.e;
    D.w=D.n+2*D.g+D.e;
    D.ny=D.nx+2*D.p;
    D.nd=D.ny+D.p;
    D.aug=D.ny+D.w+D.p;
    D.q=D.p+D.nx+D.w;
end
