function value = hash_bytes(bytes)
    %HASH_BYTES SHA256 for immutable input guards; requires MATLAB JVM.
    md = javaMethod('getInstance','java.security.MessageDigest','SHA-256');
    md.update(uint8(bytes(:)));
    value = lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2).',1,[]));
end
