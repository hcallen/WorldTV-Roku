# Sourced by deploy.sh and screenshot.sh: the Roku's address and developer password from .env (or the
# environment), and roku_curl, which signs in as rokudev without the password ever being an argument.
ROKU_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -f "$ROKU_DIR/.env" ]; then
    # shellcheck disable=SC1091
    source "$ROKU_DIR/.env"
fi
ROKU_IP="${ROKU_IP:?Set ROKU_IP in .env or environment}"
ROKU_PASS="${ROKU_PASS:?Set ROKU_PASS in .env or environment}"

# curl with the developer login, given on standard input as a config line: a backslash or a quote in the
# password is escaped as curl's config format asks.
roku_curl() {
    local pass="${ROKU_PASS//\\/\\\\}"
    pass="${pass//\"/\\\"}"
    printf 'user = "rokudev:%s"\n' "$pass" | curl --digest -K - "$@"
}
