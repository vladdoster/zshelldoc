# Test fixture: backslash-line-continuation handling.

# Plainly defined function.
plain() {
    echo plain
}

# Function whose parentheses sit on a continuation line. A backslash + newline
# is a line continuation, so this defines a function named `spread`, NOT an
# anonymous function, and `spread` must not leak into the script body.
spread \
() {
    echo spread
    plain
}
