function __jwt_decode_part --description 'Decode a base64url JWT part'
    set -l input $argv[1]
    # Handle base64url encoding (replace - with +, _ with /)
    set -l data (string replace -a '-' '+' $input | string replace -a '_' '/')
    # Add padding if needed
    set -l mod (math (string length $data)" % 4")
    if test $mod -eq 2
        set data $data"=="
    else if test $mod -eq 3
        set data $data"="
    end
    echo $data | base64 -d 2>/dev/null | jq . 2>/dev/null; or echo $data | base64 -d 2>/dev/null
end
