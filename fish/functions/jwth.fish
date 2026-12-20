function jwth --description 'Decode JWT header only'
    if test (count $argv) -eq 0
        echo "Usage: jwth <token>"
        return 1
    end
    set -l parts (string split '.' $argv[1])
    __jwt_decode_part $parts[1]
end
