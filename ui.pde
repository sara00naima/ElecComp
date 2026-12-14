/**
 * LiveCards — random "card" generator for a live electroacoustic piece
 * Clarinet (Sara), horn (Ilia), SuperCollider background, effects.
 *
 * Four cards in a 2x2 grid:
 *   top-left     Sara        (purple)
 *   top-right    Background  (green,  "with SuperCollider")
 *   bottom-left  Ilia        (light blue)
 *   bottom-right Effects     (red / pink)
 *
 * Every card draws a new random suggestion every CARD_INTERVAL seconds.
 * When a player's card says "play" (or "play harmonized"), the card shows
 * a random sequence of symbols:
 *   STACCATO         -> scattered dots of different sizes
 *   LEGATO-STACCATO  -> dashed lines
 *   LEGATO           -> solid lines
 * Thicker / bigger symbols mean MORE FORTE.
 *
 * Keys:
 *   SPACE  draw new cards now (resets the timer)
 *   1..4   redraw a single card (1 Sara, 2 Background, 3 Ilia, 4 Effects)
 *   p      pause / resume the timer
 *   s      save a screenshot to the sketch folder
 *
 * Syncing with SuperCollider later:
 *   All changes go through nextCard(i) / nextAllCards(). To drive the cards
 *   from SuperCollider instead of the fixed timer, set USE_TIMER = false and
 *   call those functions from an OSC handler (e.g. with the oscP5 library):
 *     void oscEvent(OscMessage m) {
 *       if (m.checkAddrPattern("/cards/next")) nextAllCards();
 *     }
 */

// ---------------------------------------------------------------------------
// Settings
// ---------------------------------------------------------------------------

final float CARD_INTERVAL = 10.0;   // seconds between card changes
boolean USE_TIMER = true;           // false = only external triggers (keys/OSC)

// Probability that a "play" card is shown when a player card is drawn is
// simply 1 / (number of techniques). Edit the lists below to change content.

String[] SARA_TECHNIQUES = {
  "noise with keys",
  "\"rrr\" effect",
  "squeak",
  "play"
};

String[] ILIA_TECHNIQUES = {
  "flapping",
  "frulato",
  "beatboxing",
  "play harmonized",
  "play"
};

// PLACEHOLDER content: replace with the real SuperCollider sections/effects
// once they are defined together with Ilia.
String[] BACKGROUND_STATES = {
  "drone",
  "granular texture",
  "rhythmic pulse",
  "noise wash",
  "low rumble",
  "silence"
};

String[] EFFECT_STATES = {
  "reverb",
  "delay / echo",
  "pitch shift",
  "granular freeze",
  "ring modulation",
  "no effect"
};

String[] DYNAMICS = { "pp", "p", "mp", "mf", "f", "ff" };
String[] AMOUNTS  = { "subtle", "medium", "strong" };   // PLACEHOLDER for effects

// Articulation types for the "play" symbols
final int STACCATO = 0;
final int LEGATO_STACCATO = 1;
final int LEGATO = 2;
String[] ARTICULATION_NAMES = { "STACCATO", "LEGATO-STACCATO", "LEGATO" };

// ---------------------------------------------------------------------------
// Global state
// ---------------------------------------------------------------------------

Card[] cards = new Card[4];
int lastChangeMillis = 0;
int pausedAtMillis = -1;
PFont fontTitle, fontMain, fontSmall;

// ---------------------------------------------------------------------------
// Processing entry points
// ---------------------------------------------------------------------------

void settings() {
  size(1280, 800);
  pixelDensity(displayDensity());
}

void setup() {
  surface.setTitle("LiveCards");
  fontTitle = createFont("SansSerif.bold", 30);
  fontMain  = createFont("SansSerif.bold", 40);
  fontSmall = createFont("SansSerif", 16);

  cards[0] = new Card("Sara",       "clarinet",          color(170, 80, 200),  SARA_TECHNIQUES,   true,  "dynamic", DYNAMICS);
  cards[1] = new Card("Background", "with SuperCollider", color(90, 175, 80),   BACKGROUND_STATES, false, "dynamic", DYNAMICS);
  cards[2] = new Card("Ilia",       "horn",              color(90, 170, 225),  ILIA_TECHNIQUES,   true,  "dynamic", DYNAMICS);
  cards[3] = new Card("Effects",    "",                  color(220, 100, 110), EFFECT_STATES,     false, "amount",  AMOUNTS);

  layoutCards();
  nextAllCards();
}

void draw() {
  background(245);

  // Fixed-timer mode: change all cards together every CARD_INTERVAL seconds
  if (USE_TIMER && !isPaused() && secondsLeft() <= 0) {
    nextAllCards();
  }

  for (Card c : cards) c.display();
  drawCountdown();
}

void keyPressed() {
  if (key == ' ') nextAllCards();
  else if (key >= '1' && key <= '4') nextCard(key - '1');
  else if (key == 'p' || key == 'P') togglePause();
  else if (key == 's' || key == 'S') saveFrame("livecards-####.png");
}

// ---------------------------------------------------------------------------
// Card changes (single entry points, easy to call from OSC later)
// ---------------------------------------------------------------------------

void nextAllCards() {
  for (Card c : cards) c.randomize();
  lastChangeMillis = millis();
}

void nextCard(int i) {
  if (i >= 0 && i < cards.length) cards[i].randomize();
}

// ---------------------------------------------------------------------------
// Timer helpers
// ---------------------------------------------------------------------------

boolean isPaused() {
  return pausedAtMillis >= 0;
}

void togglePause() {
  if (isPaused()) {
    // shift the reference time so the countdown continues where it stopped
    lastChangeMillis += millis() - pausedAtMillis;
    pausedAtMillis = -1;
  } else {
    pausedAtMillis = millis();
  }
}

float elapsedSeconds() {
  int now = isPaused() ? pausedAtMillis : millis();
  return (now - lastChangeMillis) / 1000.0;
}

float secondsLeft() {
  return CARD_INTERVAL - elapsedSeconds();
}

// Countdown: big number in the centre + progress bar at the bottom
void drawCountdown() {
  if (!USE_TIMER) return;
  float left = max(0, secondsLeft());
  float progress = constrain(elapsedSeconds() / CARD_INTERVAL, 0, 1);

  // centre badge
  float r = 46;
  noStroke();
  fill(255);
  ellipse(width / 2, height / 2, r * 2 + 10, r * 2 + 10);
  // remaining-time arc
  stroke(40);
  strokeWeight(6);
  noFill();
  arc(width / 2, height / 2, r * 2 - 6, r * 2 - 6, -HALF_PI, -HALF_PI + TWO_PI * (1 - progress));
  // last 3 seconds in red as a warning for the players
  fill(left <= 3 ? color(210, 50, 50) : color(40));
  textFont(fontMain);
  textAlign(CENTER, CENTER);
  text(ceil(left), width / 2, height / 2 - 4);

  // bottom progress bar
  noStroke();
  fill(220);
  rect(0, height - 8, width, 8);
  fill(left <= 3 ? color(210, 50, 50) : color(60));
  rect(0, height - 8, width * progress, 8);

  if (isPaused()) {
    fill(40);
    textFont(fontSmall);
    text("PAUSED", width / 2, height / 2 + r + 18);
  }
}

// Places the four cards in a 2x2 grid
void layoutCards() {
  float margin = 30;
  float gap = 30;
  float w = (width - 2 * margin - gap) / 2;
  float h = (height - 2 * margin - gap - 8) / 2;
  for (int i = 0; i < 4; i++) {
    int col = i % 2;
    int row = i / 2;
    cards[i].setBounds(margin + col * (w + gap), margin + row * (h + gap), w, h);
  }
}

// ---------------------------------------------------------------------------
// Card
// ---------------------------------------------------------------------------

class Card {
  String name;
  String subtitle;
  color accent;
  String[] options;
  boolean isPlayer;        // player cards can show "play" symbols
  String detailLabel;      // e.g. "dynamic" or "amount"
  String[] detailOptions;  // random values for the secondary line

  float x, y, w, h;

  String current = "";
  String detail = "";      // secondary line (articulation or dynamic)
  int lastIndex = -1;
  ArrayList<Mark> marks = new ArrayList<Mark>();

  Card(String name, String subtitle, color accent, String[] options, boolean isPlayer,
       String detailLabel, String[] detailOptions) {
    this.name = name;
    this.detailLabel = detailLabel;
    this.detailOptions = detailOptions;
    this.subtitle = subtitle;
    this.accent = accent;
    this.options = options;
    this.isPlayer = isPlayer;
  }

  void setBounds(float x, float y, float w, float h) {
    this.x = x; this.y = y; this.w = w; this.h = h;
  }

  // Draw a new random suggestion (never the same one twice in a row)
  void randomize() {
    int idx = int(random(options.length));
    if (options.length > 1) {
      while (idx == lastIndex) idx = int(random(options.length));
    }
    lastIndex = idx;
    current = options[idx];
    marks.clear();
    detail = "";

    if (isPlayer && current.startsWith("play")) {
      int articulation = int(random(3));
      detail = ARTICULATION_NAMES[articulation];
      generateMarks(articulation);
    } else {
      detail = detailOptions[int(random(detailOptions.length))];
    }
  }

  // Area inside the card reserved for the symbols
  float symX() { return x + 40; }
  float symY() { return y + 170; }
  float symW() { return w - 80; }
  float symH() { return h - 200; }

  // Builds a random left-to-right "phrase" of symbols.
  // x = time (read left to right), y = free (e.g. register), weight = dynamic.
  void generateMarks(int articulation) {
    int n;
    if (articulation == STACCATO) n = int(random(6, 14));
    else n = int(random(3, 6));

    float slot = symW() / n;
    for (int i = 0; i < n; i++) {
      float cx = symX() + slot * i + random(slot * 0.1, slot * 0.9);
      float cy = symY() + random(symH() * 0.1, symH() * 0.9);
      float dyn = random(1);   // 0 = very soft, 1 = very loud

      if (articulation == STACCATO) {
        float d = lerp(6, 26, dyn);
        marks.add(new Mark(STACCATO, cx, cy, d, dyn));
      } else {
        float len = random(slot * 0.5, slot * 0.9);
        float sx = symX() + slot * i + random(0, slot - len);
        marks.add(new Mark(articulation, sx, cy, len, dyn));
      }
    }
  }

  void display() {
    // outer coloured frame (like the sketches in the note)
    noStroke();
    fill(accent);
    rect(x, y, w, h, 14);
    // white inner card with a thin dark border
    fill(255);
    stroke(30);
    strokeWeight(2);
    rect(x + 10, y + 10, w - 20, h - 20, 6);

    // header
    noStroke();
    fill(accent);
    textFont(fontTitle);
    textAlign(LEFT, TOP);
    text(name, x + 30, y + 26);
    if (subtitle.length() > 0) {
      float nameW = textWidth(name);   // measured with fontTitle
      fill(120);
      textFont(fontSmall);
      text(subtitle, x + 30 + nameW + 12, y + 38);
    }

    // main suggestion
    fill(20);
    textFont(fontMain);
    text(current, x + 30, y + 72);

    // secondary line
    textFont(fontSmall);
    fill(110);
    if (marks.size() > 0) {
      text(detail + "   (thicker = more forte)", x + 32, y + 126);
    } else {
      text(detailLabel + ": " + detail, x + 32, y + 126);
    }

    // symbols
    for (Mark m : marks) m.display();

    // placeholder label for the non-player cards
    if (!isPlayer) {
      fill(170);
      textFont(fontSmall);
      textAlign(RIGHT, BOTTOM);
      text("placeholder content", x + w - 28, y + h - 24);
    }
  }
}

// ---------------------------------------------------------------------------
// Mark: one symbol of a "play" card
// ---------------------------------------------------------------------------

class Mark {
  int type;
  float x, y;
  float size;    // dot diameter or line length
  float dyn;     // 0..1, used for thickness

  Mark(int type, float x, float y, float size, float dyn) {
    this.type = type;
    this.x = x; this.y = y;
    this.size = size;
    this.dyn = dyn;
  }

  void display() {
    float weight = lerp(1.5, 12, dyn);
    if (type == STACCATO) {
      noStroke();
      fill(20);
      ellipse(x, y, size, size);
    } else if (type == LEGATO) {
      stroke(20);
      strokeWeight(weight);
      strokeCap(SQUARE);
      line(x, y, x + size, y);
    } else {
      // dashed line: dash length grows a little with the dynamic
      stroke(20);
      strokeWeight(weight);
      strokeCap(SQUARE);
      float dash = lerp(6, 16, dyn);
      float gapLen = dash * 0.7;
      for (float d = 0; d < size; d += dash + gapLen) {
        line(x + d, y, x + min(d + dash, size), y);
      }
    }
  }
}
