# Match the expected findings count once, after trimming comments and trailing whitespace.
{
  sub(/[[:space:]]*#.*/, "")
  sub(/[[:space:]]+$/, "")
  if ($1 == "todo-findings") {
    count++
    entry = $0
  }
}
END { print (count == 1 && entry == expected) + 0 }
