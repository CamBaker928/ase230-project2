#!/usr/bin/env bash
# Sports Card API Tests
# Cameron Baker
# Tests public routes and Sanctum bearer tokens.

set -e

BASE_URL="${BASE_URL:-http://localhost:8000}"
PASSED=0
FAILED=0
BODY=$(mktemp)
trap 'rm -f "$BODY"' EXIT

# Send a request and compare the actual and expected status
check() {
    local name="$1"
    local expected="$2"
    shift 2

    STATUS=$(curl -sS -o "$BODY" -w "%{http_code}" \
        -H "Accept: application/json" \
        -H "Content-Type: application/json" "$@")

    if [ "$STATUS" = "$expected" ]; then
        echo "PASS: $name (expected $expected, got $STATUS)"
        PASSED=$((PASSED + 1))
    else
        echo "FAIL: $name (expected $expected, got $STATUS)"
        cat "$BODY"
        echo
        FAILED=$((FAILED + 1))
    fi
}

echo "Sports Card API Tests"
echo "--------------------"

# Test public player routes
check "Get players" 200 "$BASE_URL/api/players"

check "Create player" 201 -X POST "$BASE_URL/api/players" \
    -d '{"name":"Test Player","sport":"Basketball","team":"Test Team"}'

PLAYER_ID=$(php -r '$d=json_decode(file_get_contents($argv[1]),true); echo $d["data"]["id"] ?? "";' "$BODY")

if [ -z "$PLAYER_ID" ]; then
    echo "Could not create test player."
    exit 1
fi

check "Get player" 200 "$BASE_URL/api/players/$PLAYER_ID"

check "Update player" 200 -X PUT "$BASE_URL/api/players/$PLAYER_ID" \
    -d '{"team":"Updated Team"}'

check "Invalid player data" 422 -X POST "$BASE_URL/api/players" \
    -d '{}'

# Test public card routes
check "Get cards" 200 "$BASE_URL/api/cards"

check "Create card" 201 -X POST "$BASE_URL/api/cards" \
    -d "{\"player_id\":$PLAYER_ID,\"brand\":\"Topps\",\"year\":2020,\"card_number\":\"T1\",\"card_condition\":\"Good\"}"

CARD_ID=$(php -r '$d=json_decode(file_get_contents($argv[1]),true); echo $d["data"]["id"] ?? "";' "$BODY")

if [ -z "$CARD_ID" ]; then
    echo "Could not create test card."
    exit 1
fi

check "Get card" 200 "$BASE_URL/api/cards/$CARD_ID"

check "Update card" 200 -X PUT "$BASE_URL/api/cards/$CARD_ID" \
    -d '{"card_condition":"Excellent"}'

check "Invalid card data" 422 -X POST "$BASE_URL/api/cards" \
    -d '{}'

# Test login
check "Incorrect login" 401 -X POST "$BASE_URL/api/login" \
    -d '{"email":"student@university.edu","password":"wrong"}'

check "Correct login" 200 -X POST "$BASE_URL/api/login" \
    -d '{"email":"student@university.edu","password":"student123"}'

TOKEN=$(php -r '$d=json_decode(file_get_contents($argv[1]),true); echo $d["token"] ?? "";' "$BODY")

if [ -z "$TOKEN" ]; then
    echo "Could not obtain a bearer token."
    exit 1
fi

# Test the protected user route
check "Get user without token" 401 "$BASE_URL/api/me"

check "Get user with invalid token" 401 "$BASE_URL/api/me" \
    -H "Authorization: Bearer invalid"

check "Get user with valid token" 200 "$BASE_URL/api/me" \
    -H "Authorization: Bearer $TOKEN"

# Test protected delete routes
check "Delete player without token" 401 -X DELETE \
    "$BASE_URL/api/players/$PLAYER_ID"

check "Delete player with invalid token" 401 -X DELETE \
    "$BASE_URL/api/players/$PLAYER_ID" \
    -H "Authorization: Bearer invalid"

check "Delete player who has cards" 409 -X DELETE \
    "$BASE_URL/api/players/$PLAYER_ID" \
    -H "Authorization: Bearer $TOKEN"

check "Delete card without token" 401 -X DELETE \
    "$BASE_URL/api/cards/$CARD_ID"

check "Delete card with invalid token" 401 -X DELETE \
    "$BASE_URL/api/cards/$CARD_ID" \
    -H "Authorization: Bearer invalid"

# Delete the card before deleting its player
check "Delete card with valid token" 200 -X DELETE \
    "$BASE_URL/api/cards/$CARD_ID" \
    -H "Authorization: Bearer $TOKEN"

check "Get deleted card" 404 "$BASE_URL/api/cards/$CARD_ID"

check "Delete player with valid token" 200 -X DELETE \
    "$BASE_URL/api/players/$PLAYER_ID" \
    -H "Authorization: Bearer $TOKEN"

check "Get deleted player" 404 "$BASE_URL/api/players/$PLAYER_ID"

# Test logout and token revocation
check "Logout without token" 401 -X POST "$BASE_URL/api/logout"

check "Logout with invalid token" 401 -X POST "$BASE_URL/api/logout" \
    -H "Authorization: Bearer invalid"

check "Logout with valid token" 200 -X POST "$BASE_URL/api/logout" \
    -H "Authorization: Bearer $TOKEN"

check "Use token after logout" 401 "$BASE_URL/api/me" \
    -H "Authorization: Bearer $TOKEN"

echo "--------------------"
echo "Passed: $PASSED"
echo "Failed: $FAILED"

if [ "$FAILED" -ne 0 ]; then
    exit 1
fi
