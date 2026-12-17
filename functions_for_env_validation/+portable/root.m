function folder=root
    %ROOT 自分自身から配布rootを解決。作業ディレクトリに依存しない。
    folder=fileparts(fileparts(fileparts(mfilename('fullpath'))));
end
