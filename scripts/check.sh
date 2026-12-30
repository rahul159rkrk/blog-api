#!/usr/bin/env bash
# Blog API ka full check. Server port 8080 par chalna chahiye.
BASE="http://localhost:8080"
BODY=$(mktemp)
PASS=0; FAIL=0
N=$(date +%s)
A="a$N@example.com"; B="b$N@example.com"; PW="secret123"
J=(-H "Content-Type: application/json")

ok()  { echo "PASS  $1"; PASS=$((PASS+1)); }
bad() { echo "FAIL  $1"; FAIL=$((FAIL+1)); }

check() {   # check "naam" expected_status curl_options...
  local name="$1" want="$2" got; shift 2
  got=$(curl -s -o "$BODY" -w '%{http_code}' "$@")
  if [ "$got" = "$want" ]; then ok "$name ($got)"
  else bad "$name: chahiye $want, aaya $got  $(head -c 200 "$BODY")"; fi
}
has()    { if grep -q "$2" "$BODY"; then ok "$1"; else bad "$1"; fi; }
hasnot() { if grep -qE "$2" "$BODY"; then bad "$1"; else ok "$1"; fi; }

if ! curl -s -o /dev/null "$BASE/users"; then
  echo "Server nahi chal raha. Pehle ./mvnw spring-boot:run chalao."; exit 1
fi

check "Home page" 200 "$BASE/"
has   "Form mein password field" "getElementById(.password.)"

check "User A register" 201 "${J[@]}" -d "{\"name\":\"TestA\",\"email\":\"$A\",\"password\":\"$PW\"}" "$BASE/users"
check "User B register" 201 "${J[@]}" -d "{\"name\":\"TestB\",\"email\":\"$B\",\"password\":\"$PW\"}" "$BASE/users"
check "Duplicate email" 409 "${J[@]}" -d "{\"name\":\"TestA\",\"email\":\"$A\",\"password\":\"$PW\"}" "$BASE/users"
check "Galat user data" 400 "${J[@]}" -d '{"name":"","email":"abc","password":"1"}' "$BASE/users"
check "Users list" 200 "$BASE/users"
hasnot "Users list mein email/password nahi" '"(email|password)"'

check "Post bina login" 401 "${J[@]}" -d '{"title":"x","content":"y"}' "$BASE/posts"
check "Galat password" 401 -u "$A:galat123" "${J[@]}" -d '{"title":"x","content":"y"}' "$BASE/posts"
check "Post banana" 201 -u "$A:$PW" "${J[@]}" -d "{\"title\":\"Check post $N\",\"content\":\"test\"}" "$BASE/posts"
ID=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["id"])' "$BODY" 2>/dev/null)
check "Khali post" 400 -u "$A:$PW" "${J[@]}" -d '{"title":"","content":""}' "$BASE/posts"
check "Post padhna" 200 "$BASE/posts/$ID"
check "Search" 200 "$BASE/posts?search=Check%20post%20$N"
has    "Search mein post mili" "\"totalElements\":1"
hasnot "Post mein email/password nahi" '"(email|password)"'

check "Dusre user ka edit" 403 -u "$B:$PW" -X PUT "${J[@]}" -d '{"title":"hack","content":"hack"}' "$BASE/posts/$ID"
check "Apni post edit" 200 -u "$A:$PW" -X PUT "${J[@]}" -d '{"title":"Edited","content":"edited"}' "$BASE/posts/$ID"

check "Comment bina login" 401 "${J[@]}" -d '{"text":"hi"}' "$BASE/posts/$ID/comments"
check "Comment karna" 201 -u "$B:$PW" "${J[@]}" -d '{"text":"nice"}' "$BASE/posts/$ID/comments"
check "Khali comment" 400 -u "$B:$PW" "${J[@]}" -d '{"text":""}' "$BASE/posts/$ID/comments"
check "Comments list" 200 "$BASE/posts/$ID/comments"
has    "List mein comment hai" '"text":"nice"'

check "Dusre user ka delete" 403 -u "$B:$PW" -X DELETE "$BASE/posts/$ID"
check "Comment wali post delete" 204 -u "$A:$PW" -X DELETE "$BASE/posts/$ID"
check "Delete ke baad" 404 "$BASE/posts/$ID"

rm -f "$BODY"
echo "-----"
echo "PASS: $PASS   FAIL: $FAIL"
