function hash=digest(value)
    hash=qp.hash_bytes(unicode2native(certificate_cache.encode(value),'UTF-8'));
end
