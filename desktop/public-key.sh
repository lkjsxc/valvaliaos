# Accept one plain OpenSSH Ed25519 public key. Discard any comment.
# The prefix encodes the algorithm name and the 32-byte public key length.
desktop_public_key() {
    LC_ALL=C awk '
        NR == 1 && /^ssh-ed25519[ \t]/ && length($2) == 68 &&
        $2 ~ /^AAAAC3NzaC1lZDI1NTE5AAAAI[A-P][A-Za-z0-9+\/]+$/ { key=$2 }
        END {
            if (NR != 1 || key == "") exit 1
            print "ssh-ed25519", key
        }
    ' "$1"
}
