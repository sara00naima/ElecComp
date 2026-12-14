# LiveCards

Random "cards" that guide a live electroacoustic performance for clarinet, horn and electronics.
Project for the *Electroacoustic Composition* course.

![Preview](preview.png)

## Concept

During the performance a screen shows four cards. Every few seconds each card draws a new random
suggestion that tells the performers (and the electronics) what to do next. The piece is never
the same twice: the structure comes from chance, the sound comes from the players' reactions to it.

| Card | Colour | Who / what |
|------|--------|------------|
| **Sara** | purple | clarinet |
| **Background** | green | background sound generated with SuperCollider |
| **Ilia** | light blue | horn |
| **Effects** | red / pink | effects on the live sound |

## Roles

- **Sara** (clarinet): graphics, this Processing sketch.
- **Ilia** (horn): background sound, generated in SuperCollider.

## Card contents

**Sara (clarinet):** noise with keys, "rrr" effect, squeak, play

**Ilia (horn):** flapping, frulato, beatboxing, play harmonized, play

**Background** and **Effects** currently show *placeholder* content (e.g. drone, granular texture,
reverb, delay). It will be replaced once the SuperCollider part is defined.

Techniques other than "play" come with a random dynamic (pp to ff).

### "Play" symbols

When a card says **play** or **play harmonized**, it shows a short random phrase, read from
left to right, in one of three articulations:

| Articulation | Symbol |
|--------------|--------|
| STACCATO | scattered dots of different sizes |
| LEGATO-STACCATO | dashed lines |
| LEGATO | solid lines |

**Thicker (or bigger) means more forte.**

## How to run

1. Install [Processing 4](https://processing.org/download).
2. Keep `LiveCards.pde` inside a folder named `LiveCards`.
3. Open it in Processing and press **Run**.

### Keys

| Key | Action |
|-----|--------|
| `SPACE` | draw new cards now (resets the timer) |
| `1` – `4` | redraw one card (1 Sara, 2 Background, 3 Ilia, 4 Effects) |
| `p` | pause / resume the timer |
| `s` | save a screenshot to the sketch folder |

## Timing

In this prototype all cards change together every **10 seconds** (`CARD_INTERVAL` at the top of
the sketch). A countdown in the centre shows the time left and turns red in the last 3 seconds.

## Planned: sync with SuperCollider

The goal is to let the SuperCollider part decide when the cards change, so the graphics follow the
background sound. All changes already go through two functions, `nextAllCards()` and
`nextCard(i)`, so the plan is:

1. Set `USE_TIMER = false` in the sketch.
2. Install the **oscP5** library in Processing.
3. Call those functions when an OSC message arrives, for example:

```java
void oscEvent(OscMessage m) {
  if (m.checkAddrPattern("/cards/next")) nextAllCards();
}
```

On the SuperCollider side, a message such as `NetAddr("127.0.0.1", 12000).sendMsg("/cards/next")`
would then trigger the change. The address and port are still to be agreed.

## Customising

All the lists of techniques, background states, effects and dynamics are at the top of
`LiveCards.pde`. Edit them to change what can appear on the cards.
