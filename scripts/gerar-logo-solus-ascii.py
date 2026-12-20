#!/usr/bin/env python3
# Logo ASCII do Solus desenhado à mão sobre uma grade 36x17.
# $1 #ECEFF4 velas/espuma · $2 #81A1C1 casco/mar · $3 #5E81AC aro · $4 #4C566A miolo
import sys
COLS, ROWS = 36, 17
LARG = [12, 20, 26, 30, 32, 34, 36, 36, 36, 36, 36, 34, 32, 30, 26, 20, 12]
G = [[" "] * COLS for _ in range(ROWS)]   # caracteres
C = [[None] * COLS for _ in range(ROWS)]  # cores

def put(r, c, s, cor):
    for i, ch in enumerate(s):
        G[r][c + i] = ch; C[r][c + i] = cor

# círculo: miolo + aro
for r, w in enumerate(LARG):
    s = (COLS - w) // 2; e = s + w - 1
    for c in range(s, e + 1):
        put(r, c, ".", "4")
    if r == 0:
        put(r, s, "_" * w, "3")
    elif r == ROWS - 1:
        put(r, s, "`" + "-" * (w - 2) + "'", "3")
    elif r <= 5:
        put(r, s, "/", "3"); put(r, e, "\\", "3")
    elif r <= 10:
        put(r, s, "|", "3"); put(r, e, "|", "3")
    else:
        put(r, s, "\\", "3"); put(r, e, "/", "3")

# vela grande: borda esquerda diagonal, direita quase vertical
put(0, 13, ".", "1")
dir_ = {1: ("\\", 14), 2: ("\\", 15), 3: ("\\", 16), 4: ("|", 16), 5: ("\\", 17),
        6: ("|", 17), 7: ("|", 17), 8: ("|", 17), 9: ("|", 17), 10: ("|", 17)}
for r in range(1, 11):
    esq = 13 - r
    ch, d = dir_[r]
    put(r, esq, "/", "1")
    put(r, esq + 1, "#" * (d - esq - 1), "1")
    put(r, d, ch, "1")

# vela média (bujarrona): mastro vertical, borda direita diagonal
put(4, 21, ".", "1")
for r in range(5, 11):
    n = r - 5
    put(r, 21, "|", "1")
    put(r, 22, "#" * n, "1")
    put(r, 22 + n, "\\", "1")

# vela pequena: faixa inclinada para a direita, como a terceira vela do logo
put(6, 26, ".", "1")
for r, (c, n) in {7: (26, 1), 8: (27, 2), 9: (28, 3), 10: (29, 4)}.items():
    put(r, c, "\\", "1"); put(r, c + 1, "#" * n, "1"); put(r, c + 1 + n, "\\", "1")

# casco, espuma e mar
put(11, 2, "=" * 32, "2")
put(12, 3, "~" * 30, "1")
for r in (13, 14, 15):
    w = LARG[r]; s = (COLS - w) // 2
    put(r, s + 1, "o" * (w - 2), "2")

saida = []
for r in range(ROWS):
    s, atual = "", None
    for c in range(COLS):
        ch = G[r][c]
        if ch != " " and C[r][c] != atual:
            s += "$" + C[r][c]; atual = C[r][c]
        s += ch
    saida.append(s.rstrip())
print("\n".join(saida))
