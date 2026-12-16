#!/usr/bin/env python3
"""Genera la música y los efectos de sonido del juego en sonidos/*.wav.

Todo se sintetiza desde cero (solo con la biblioteca estándar de Python), así
que no hay problemas de licencias. Para cambiar algo, edita este archivo y
vuelve a ejecutarlo:

    python3 herramientas/generar_sonidos.py

Luego abre el proyecto en Godot (o ejecuta `godot --headless --import`) para
que importe los archivos nuevos.
"""

import array
import math
import os
import random
import wave

TASA = 22050
CARPETA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "sonidos")


# --- Utilidades ---------------------------------------------------------------

def silencio(segundos):
    return [0.0] * int(segundos * TASA)


def mezclar(destino, fuente, inicio_seg, volumen=1.0, envolver=False):
    """Suma «fuente» en «destino» desde inicio_seg. Con envolver, lo que pasa
    del final vuelve al principio (para que la música dé la vuelta sin cortes)."""
    i0 = int(inicio_seg * TASA)
    n = len(destino)
    for k, v in enumerate(fuente):
        i = i0 + k
        if i >= n:
            if not envolver:
                break
            i %= n
        destino[i] += v * volumen


def normalizar(muestras, pico=0.89):
    m = max(1e-9, max(abs(v) for v in muestras))
    return [v * pico / m for v in muestras]


def guardar(nombre, muestras, desvanecer=True):
    """Guarda un WAV mono de 16 bits. Los efectos terminan con un desvanecido
    corto para no hacer «clic» al final (la música no, porque da la vuelta)."""
    if desvanecer:
        n = min(len(muestras), int(0.03 * TASA))
        for k in range(n):
            muestras[len(muestras) - 1 - k] *= k / n
    os.makedirs(CARPETA, exist_ok=True)
    datos = array.array("h", (int(max(-1.0, min(1.0, v)) * 32767) for v in muestras))
    ruta = os.path.join(CARPETA, nombre + ".wav")
    with wave.open(ruta, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(TASA)
        w.writeframes(datos.tobytes())
    print(f"{ruta}  {len(muestras) / TASA:.2f} s")


def frecuencia(midi):
    return 440.0 * 2 ** ((midi - 69) / 12)


def paso_bajo(muestras, corte):
    """Filtro de un polo. «corte» en Hz; puede ser una función del índice."""
    salida = []
    y = 0.0
    for i, x in enumerate(muestras):
        fc = corte(i) if callable(corte) else corte
        a = 1.0 - math.exp(-2 * math.pi * fc / TASA)
        y += a * (x - y)
        salida.append(y)
    return salida


def paso_alto(muestras, corte):
    bajo = paso_bajo(muestras, corte)
    return [x - b for x, b in zip(muestras, bajo)]


def ruido(segundos, rng):
    return [rng.uniform(-1, 1) for _ in range(int(segundos * TASA))]


# --- Instrumentos -------------------------------------------------------------

def cuerda(freq, segundos, rng, brillo=0.5, decaimiento=0.996):
    """Cuerda pulsada (Karplus-Strong): suena a guitarra o charango."""
    n = max(2, int(TASA / freq))
    buf = paso_bajo([rng.uniform(-1, 1) for _ in range(n)], 2000 + 9000 * brillo)
    salida = []
    total = int(segundos * TASA)
    i = 0
    for _ in range(total):
        actual = buf[i]
        siguiente = buf[(i + 1) % n]
        buf[i] = (actual + siguiente) * 0.5 * decaimiento
        salida.append(actual)
        i = (i + 1) % n
    # Ataque suave y cola que se apaga
    ataque = int(0.004 * TASA)
    for k in range(min(ataque, total)):
        salida[k] *= k / ataque
    cola = int(0.08 * TASA)
    for k in range(cola):
        salida[total - 1 - k] *= k / cola
    return salida


def bajo(freq, segundos):
    """Bajo suave: seno con un poco de segundo armónico."""
    total = int(segundos * TASA)
    salida = []
    for k in range(total):
        t = k / TASA
        env = min(1.0, t / 0.01) * math.exp(-t * 2.2)
        salida.append(env * (math.sin(2 * math.pi * freq * t) + 0.25 * math.sin(4 * math.pi * freq * t)))
    return salida


def campana(freq, segundos, decaimiento=4.0):
    """Campanita: parciales inarmónicos que se apagan a distinta velocidad."""
    parciales = [(1.0, 1.0, 1.0), (2.76, 0.45, 1.8), (5.40, 0.22, 3.0), (8.93, 0.10, 4.5)]
    total = int(segundos * TASA)
    salida = []
    for k in range(total):
        t = k / TASA
        v = 0.0
        for mult, amp, rapidez in parciales:
            v += amp * math.exp(-t * decaimiento * rapidez) * math.sin(2 * math.pi * freq * mult * t)
        salida.append(v * min(1.0, t / 0.002))
    return salida


# --- Música -------------------------------------------------------------------

# Re mayor. Acordes como (nota del bajo, notas del acorde) en MIDI.
ACORDES = {
    "D": (38, [50, 54, 57, 62, 66, 69]),
    "G": (43, [50, 55, 59, 62, 67, 71]),
    "A": (45, [52, 57, 61, 64, 69, 73]),
    "Bm": (47, [50, 54, 59, 62, 66, 71]),
}
PARTE_A = ["D", "G", "A", "D", "Bm", "G", "A", "D"]
PARTE_B = ["G", "A", "D", "Bm", "G", "A", "D", "D"]
# Melodía de la parte B: por compás, (corchea de inicio, nota MIDI, duración en corcheas)
MELODIA_B = [
    [(0, 83, 3), (3, 81, 1), (4, 79, 1), (5, 81, 1)],
    [(0, 76, 3), (3, 78, 1), (4, 76, 1), (5, 73, 1)],
    [(0, 74, 3), (3, 78, 3)],
    [(0, 78, 2), (2, 74, 1), (3, 71, 3)],
    [(0, 79, 3), (3, 83, 1), (4, 81, 1), (5, 79, 1)],
    [(0, 81, 3), (3, 76, 1), (4, 78, 1), (5, 79, 1)],
    [(0, 78, 3), (3, 76, 1), (4, 74, 1), (5, 76, 1)],
    [(0, 74, 6)],
]
CORCHEA = 0.22   # segundos: compás de 6/8 = 1,32 s


def musica():
    rng = random.Random(1810)
    compases = [(c, None) for c in PARTE_A] + [(c, m) for c, m in zip(PARTE_B, MELODIA_B)]
    compases = compases * 2
    total = len(compases) * 6 * CORCHEA
    pista = silencio(total)
    for numero, (nombre, melodia) in enumerate(compases):
        nota_bajo, notas = ACORDES[nombre]
        inicio = numero * 6 * CORCHEA
        mezclar(pista, bajo(frecuencia(nota_bajo), 1.3), inicio, 0.55, envolver=True)
        # Arpegio de guitarra en 6/8 con un rasgueo en el cuarto tiempo.
        orden = [0, 2, 3, None, 4, 2]
        for corchea, indice in enumerate(orden):
            t = inicio + corchea * CORCHEA + rng.uniform(0, 0.006)
            if indice is None:
                for j, n in enumerate(notas[1:5]):
                    mezclar(pista, cuerda(frecuencia(n), 1.1, rng, 0.45), t + j * 0.012, 0.16, envolver=True)
            else:
                acento = 0.34 if corchea == 0 else 0.26
                mezclar(pista, cuerda(frecuencia(notas[indice]), 1.4, rng, 0.4), t, acento, envolver=True)
        # Melodía tipo charango (más aguda y brillante, con trémolo en notas largas).
        if melodia:
            for corchea, nota, dur in melodia:
                t = inicio + corchea * CORCHEA
                golpes = 1 if dur < 3 else dur * 2
                for g in range(golpes):
                    vol = 0.30 if g == 0 else 0.17
                    mezclar(pista, cuerda(frecuencia(nota), 0.7, rng, 0.85, 0.993), t + g * CORCHEA / 2, vol, envolver=True)
    # Un poco de eco para darle espacio.
    retardo = int(0.33 * TASA)
    for i in range(len(pista)):
        pista[i] += 0.22 * pista[i - retardo]
    pista = paso_bajo(pista, 7000)
    return normalizar(pista, 0.8)


# --- Efectos ------------------------------------------------------------------

def sobre_sacudir():
    """Envoltorio metálico arrugándose, cada vez más fuerte (≈1,1 s)."""
    rng = random.Random(7)
    dur = 1.15
    salida = silencio(dur)
    t = 0.0
    while t < dur - 0.03:
        progreso = t / dur
        largo = rng.uniform(0.006, 0.025)
        grano = paso_alto(ruido(largo, rng), 2500)
        for k in range(len(grano)):
            grano[k] *= math.sin(math.pi * k / len(grano))
        mezclar(salida, grano, t, (0.25 + 0.75 * progreso) * rng.uniform(0.4, 1.0))
        t += rng.uniform(0.012, 0.05) * (1.2 - progreso)
    return normalizar(salida, 0.7)


def sobre_rasgar():
    """Rasgado del sobre con un destello brillante (≈0,9 s)."""
    rng = random.Random(11)
    dur = 0.4
    r = ruido(dur, rng)
    total = len(r)
    # Tirones irregulares que forman el «rrrip».
    for k in range(total):
        t = k / TASA
        tirones = 0.55 + 0.45 * math.sin(2 * math.pi * 38 * t + 3 * math.sin(2 * math.pi * 7 * t))
        r[k] *= tirones * min(1.0, t / 0.01) * math.exp(-t * 6)
    r = paso_bajo(paso_alto(r, 400), lambda i: 9000 - 6500 * i / total)
    salida = silencio(0.95)
    mezclar(salida, r, 0.0, 1.0)
    for j, f in enumerate([1568, 2093, 2637, 3136]):
        mezclar(salida, campana(f, 0.6, 5.0), 0.08 + j * 0.035, 0.18)
    return normalizar(salida, 0.8)


def carta_voltear():
    """«Fwip» corto de una carta al darse vuelta."""
    rng = random.Random(3)
    dur = 0.16
    r = paso_bajo(paso_alto(ruido(dur, rng), 1200), 6000)
    total = len(r)
    for k in range(total):
        x = k / total
        r[k] *= math.sin(math.pi * x) ** 2
    salida = silencio(0.2)
    mezclar(salida, r, 0.0, 1.0)
    clic = [math.exp(-k / 40) * math.sin(2 * math.pi * 1800 * k / TASA) for k in range(400)]
    mezclar(salida, clic, 0.07, 0.35)
    return normalizar(salida, 0.6)


def carta_epica():
    """Arpegio de campanitas (Épica)."""
    salida = silencio(1.4)
    for j, nota in enumerate([76, 80, 83, 88]):
        mezclar(salida, campana(frecuencia(nota), 1.2, 3.0), j * 0.07, 0.5)
    return normalizar(salida, 0.75)


def carta_legendaria():
    """Golpe grave, arpegio largo y brillo sostenido (Legendaria)."""
    salida = silencio(2.4)
    golpe = [math.exp(-k / TASA * 5) * math.sin(2 * math.pi * (70 - 25 * k / TASA) * k / TASA) for k in range(int(0.8 * TASA))]
    mezclar(salida, golpe, 0.0, 0.9)
    for j, nota in enumerate([74, 78, 81, 86, 90, 93]):
        mezclar(salida, campana(frecuencia(nota), 1.8, 2.2), 0.05 + j * 0.065, 0.42)
    for nota in [86, 90, 93]:
        mezclar(salida, campana(frecuencia(nota), 2.0, 1.2), 0.5, 0.2)
    return normalizar(salida, 0.85)


if __name__ == "__main__":
    guardar("musica", musica(), desvanecer=False)
    guardar("sobre_sacudir", sobre_sacudir())
    guardar("sobre_rasgar", sobre_rasgar())
    guardar("carta_voltear", carta_voltear())
    guardar("carta_epica", carta_epica())
    guardar("carta_legendaria", carta_legendaria())
