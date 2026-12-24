#!/usr/bin/env python3
"""Desenha o icone do app (android/app/src/main/res/mipmap-*/ic_launcher.png).

Um terminal de loja com QR na tela, no tile escuro da marca: e o mesmo tipo de desenho
de ~/src/ibirapay-pdv-provision/tool/make_icon.py (aquele e o tile teal com o check, para
provisionar), assim Caixa, Carteira e provisioner nunca se parecem na launcher.

Precisa de Pillow: python3 -m venv /tmp/venv && /tmp/venv/bin/pip install pillow
Uso: python3 tool/make-icon.py [caminho-para-o-mestre-512.png]
"""
import os
import sys
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
S = 2048  # desenhado em 4x e reduzido depois, para as bordas sairem limpas
DARK = (15, 17, 20)          # o tile escuro da marca
PAPER = (242, 247, 246)      # o corpo do terminal
SCREEN = (15, 74, 71)        # a tela
MINT = (143, 232, 216)       # o QR
KEYS = (155, 184, 180)       # o teclado

img = Image.new("RGBA", (S, S), (0, 0, 0, 0))

# tile: quadrado arredondado na cor da marca
grad = Image.new("RGBA", (S, S))
gd = ImageDraw.Draw(grad)
for y in range(S):
    gd.line([(0, y), (S, y)], fill=DARK + (255,))
mask = Image.new("L", (S, S), 0)
ImageDraw.Draw(mask).rounded_rectangle((0, 0, S - 1, S - 1), radius=460, fill=255)
img.paste(grad, (0, 0), mask)

d = ImageDraw.Draw(img)
d.rounded_rectangle((560, 300, 1488, 1748), radius=170, fill=PAPER)      # corpo do terminal
d.rounded_rectangle((680, 430, 1368, 1120), radius=80, fill=SCREEN)      # tela
x0, y0, cell = 780, 530, 100                                            # QR na tela
for r in range(6):
    for c in range(6):
        if (r * 7 + c * 3 + ((r * c) % 5)) % 3 < 2:
            d.rectangle((x0 + c * cell, y0 + r * cell, x0 + (c + 1) * cell - 12, y0 + (r + 1) * cell - 12), fill=MINT)
for y in (1290, 1470, 1650):                                            # teclado
    for x in (760, 1024, 1288):
        d.ellipse((x - 56, y - 56, x + 56, y + 56), fill=KEYS)

# 48/72/96/144/192 px: mdpi, hdpi, xhdpi, xxhdpi, xxxhdpi
for density, px in (("mdpi", 48), ("hdpi", 72), ("xhdpi", 96), ("xxhdpi", 144), ("xxxhdpi", 192)):
    out = os.path.join(ROOT, "android", "app", "src", "main", "res", f"mipmap-{density}", "ic_launcher.png")
    img.resize((px, px), Image.LANCZOS).save(out, optimize=True)
    print(out)

if len(sys.argv) > 1:  # o mestre de 512, para o repositorio F-Droid e para a pagina de download
    img.resize((512, 512), Image.LANCZOS).save(sys.argv[1])
    print(sys.argv[1])
