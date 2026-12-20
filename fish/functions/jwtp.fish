function jwtp --description 'Decode JWT payload only'
    if test (count $argv) -eq 0
        echo "Usage: jwtp <token>"
        return 1
    end
    set -l parts (string split '.' $argv[1])
    __jwt_decode_part $parts[2]
end
