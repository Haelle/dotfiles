function jwt --description 'Decode a JWT token (header + payload)'
    if test (count $argv) -eq 0
        echo "Usage: jwt <token>"
        return 1
    end

    set -l parts (string split '.' $argv[1])
    if test (count $parts) -lt 2
        echo "Invalid JWT format"
        return 1
    end

    echo "=== Header ==="
    __jwt_decode_part $parts[1]
    echo ""
    echo "=== Payload ==="
    __jwt_decode_part $parts[2]
end
