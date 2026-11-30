from PIL import Image, ImageDraw

S = 2048
im = Image.new('RGB', (S, S), (48, 63, 159))
d = ImageDraw.Draw(im)
white, gold = (255, 255, 255), (255, 193, 7)

def line(a, b, w, c):
    d.line([a, b], fill=c, width=w)
    for x, y in (a, b):
        d.ellipse([x - w/2, y - w/2, x + w/2, y + w/2], fill=c)

line((690, 520), (1360, 520), 110, white)
line((860, 540), (820, 900), 110, white)
line((1180, 540), (1210, 900), 110, white)

d.arc([404, 1123, 1644, 2177], 180, 360, fill=gold, width=90)
line((330, 1480), (1718, 1480), 90, gold)
for x in (660, 842, 1024, 1206, 1388):
    top = 1650 - 527 * (1 - ((x - 1024) / 620) ** 2) ** 0.5 + 45
    line((x, top), (x, 1480), 38, gold)

sizes = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96,
         'xxhdpi': 144, 'xxxhdpi': 192}
for name, size in sizes.items():
    path = f'android/app/src/main/res/mipmap-{name}/ic_launcher.png'
    im.resize((size, size), Image.LANCZOS).save(path)
