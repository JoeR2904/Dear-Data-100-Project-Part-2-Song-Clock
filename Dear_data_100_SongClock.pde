// Dear Data 100: Music Clock
// Data: data/songs.csv with columns ID,Date,Time,Song,Genre,Activity,Mood

Table table;
ArrayList<SongLine> lines = new ArrayList<SongLine>();
ArrayList<ActivityDot> dots = new ArrayList<ActivityDot>();

String[] slots = {"Morning", "Afternoon", "Evening", "Night"};
color[] slotBg;          // background colour for each time of day
color neutralBg;
color currentBg;

String[] genreNames = {"Hip-Hop / Rap", "R&B / Soul", "Electronic", "Rock / Alternative", "Jazzy / Vocal", "Unlabelled"};
color[] genreCols;

String[] activityNames = {"Walking", "Train", "Bus", "Driving", "Video Games", "Gym"};
color[] activityCols;

float cx, cy, innerR = 70, outerR;
SongLine hovered = null;

void setup() {
  size(1000, 800);
  smooth(8);
  cx = width * 0.42;
  cy = height / 2;
  outerR = 330;

  slotBg = new color[] {
    color(120, 140, 160),   // morning - grey blue
    color(70, 140, 220),    // afternoon - blue
    color(240, 160, 60),    // evening - yellow orange
    color(15, 25, 70)       // night - dark blue
  };
  neutralBg = color(25);
  currentBg = neutralBg;

  genreCols = new color[] {
    color(235, 70, 70),     // hip-hop
    color(170, 90, 230),    // r&b
    color(40, 220, 230),    // electronic
    color(90, 210, 110),    // rock / alternative
    color(250, 200, 60),    // jazzy / vocal
    color(150)              // unlabelled
  };

  activityCols = new color[] {
    color(255, 255, 255),   // walking
    color(120, 200, 255),   // train
    color(255, 150, 200),   // bus
    color(255, 120, 40),    // driving
    color(140, 255, 140),   // video games
    color(255, 240, 80)     // gym
  };

  table = loadTable("songs.csv", "header, csv");
  buildLines();
  for (SongLine s : lines) dots.add(new ActivityDot(s.activity));

  textFont(createFont("SansSerif", 13));
}

void buildLines() {
  // count songs per time slot so lines arent packed together
  int[] totals = new int[4];
  for (TableRow r : table.rows()) {
    int t = slotIndex(r.getString("Time"));
    if (t >= 0) totals[t]++;
  }
  int[] placed = new int[4];

  for (TableRow r : table.rows()) {
    int t = slotIndex(r.getString("Time"));
    if (t < 0) continue;

    // each section is 90 degrees to make sure each is even and looks like a clock
    float start = -HALF_PI + t * HALF_PI;
    float margin = radians(6);
    float step = (HALF_PI - 2 * margin) / max(1, totals[t] - 1);
    float angle = start + margin + placed[t] * step;
    placed[t]++;

    SongLine s = new SongLine();
    s.title = r.getString("Song");
    s.genreLabel = clean(r.getString("Genre"));
    s.genre = genreFamily(s.genreLabel);
    s.activity = activityIndex(r.getString("Activity"));
    s.mood = clean(r.getString("Mood"));
    s.slot = t;
    s.angle = angle;
    s.len = moodLength(s.mood);
    lines.add(s);
  }
}

void draw() {
  // find which line the mouse is hovering over
  hovered = null;
  float best = 9999;
  for (SongLine s : lines) {
    float d = s.distanceToMouse();
    if (d < 6 && d < best) { best = d; hovered = s; }
  }

  // makes the background colour increase when hovering over a song
  color target = (hovered == null) ? neutralBg : slotBg[hovered.slot];
  currentBg = lerpColor(currentBg, target, 0.08);
  background(currentBg);

  // activity dots move behind the clock
  for (ActivityDot d : dots) { d.update(); d.display(); }

  drawClockFace();
  for (SongLine s : lines) s.display(s == hovered);

  drawLegend();
  if (hovered != null) drawTooltip(hovered);
}

void drawClockFace() {
  noFill();
  stroke(255, 60);
  strokeWeight(1);
  circle(cx, cy, outerR * 2 + 20);
  circle(cx, cy, innerR * 2);

  // dividing lines between sections and section labels
  for (int i = 0; i < 4; i++) {
    float a = -HALF_PI + i * HALF_PI;
    line(cx + cos(a) * innerR, cy + sin(a) * innerR,
         cx + cos(a) * (outerR + 10), cy + sin(a) * (outerR + 10));

    float mid = a + QUARTER_PI;
    fill(255, 200);
    noStroke();
    textAlign(CENTER, CENTER);
    textSize(15);
    text(slots[i], cx + cos(mid) * (outerR + 40), cy + sin(mid) * (outerR + 40));
    noFill();
    stroke(255, 60);
  }

  fill(255, 220);
  noStroke();
  textSize(14);
  text(lines.size() + " songs", cx, cy);
}

void drawLegend() {
  float x = width - 200, y = 60;
  textAlign(LEFT, CENTER);
  textSize(13);
  fill(255);
  text("Genre (line colour)", x, y);
  for (int i = 0; i < genreNames.length; i++) {
    y += 22;
    stroke(genreCols[i]); strokeWeight(4);
    line(x, y, x + 24, y);
    noStroke(); fill(255);
    text(genreNames[i], x + 34, y);
  }

  y += 40;
  text("Activity (moving dots)", x, y);
  for (int i = 0; i < activityNames.length; i++) {
    y += 22;
    noStroke(); fill(activityCols[i]);
    circle(x + 12, y, 9);
    fill(255);
    text(activityNames[i], x + 34, y);
  }

  y += 40;
  fill(255, 180);
  text("Line length = mood energy", x, y);
  text("Hover a line to see its time of day", x, y + 20);
}

void drawTooltip(SongLine s) {
  String txt = s.title + "\n" +
               (s.genreLabel.equals("") ? "Genre not recorded" : s.genreLabel) + "\n" +
               activityNames[max(0, s.activity)] + " · " + s.mood + " · " + slots[s.slot];
  textSize(13);
  textAlign(LEFT, TOP);
  float w = 230, h = 64;
  float tx = constrain(mouseX + 15, 0, width - w - 5);
  float ty = constrain(mouseY + 15, 0, height - h - 5);
  noStroke();
  fill(0, 180);
  rect(tx, ty, w, h, 6);
  fill(255);
  text(txt, tx + 10, ty + 8);
}

// below is all the classes used

class SongLine {
  String title, genreLabel, mood;
  int genre, activity, slot;
  float angle, len;

  float x1() { return cx + cos(angle) * innerR; }
  float y1() { return cy + sin(angle) * innerR; }
  float x2() { return cx + cos(angle) * (innerR + len); }
  float y2() { return cy + sin(angle) * (innerR + len); }

  void display(boolean hot) {
    // adds a shiny pulse effect to the lines when hovering over
    float pulse = 0.75 + 0.25 * sin(frameCount * 0.05 + angle * 8);
    color c = genreCols[genre];
    stroke(red(c), green(c), blue(c), hot ? 255 : 200 * pulse);
    strokeWeight(hot ? 5 : 2.2);
    line(x1(), y1(), x2(), y2());
    noStroke();
    fill(c);
    circle(x2(), y2(), hot ? 10 : 5);
  }

  // makes sure the lines only pulse when the mouse is directly on it
  float distanceToMouse() {
    float ax = x1(), ay = y1(), bx = x2(), by = y2();
    float dx = bx - ax, dy = by - ay;
    float t = constrain(((mouseX - ax) * dx + (mouseY - ay) * dy) / (dx * dx + dy * dy), 0, 1);
    return dist(mouseX, mouseY, ax + t * dx, ay + t * dy);
  }
}
// I made it so the dots speed and pulse change depending on the typical speed of the activity and mood
class ActivityDot {
  int activity;
  PVector pos, vel;
  float size, phase;

  ActivityDot(int a) {
    activity = max(0, a);
    pos = new PVector(random(width), random(height));
    float speed = 1;
    if (activity == 0) speed = 0.8;        // walking: slow wander
    if (activity == 1) speed = 1.8;        // train: steady and quick
    if (activity == 2) speed = 1.2;        // bus: steady
    if (activity == 3) speed = 2.4;        // driving: fast
    if (activity == 4) speed = 1.0;        // video games: jittery
    if (activity == 5) speed = 2.0;        // gym: energetic
    vel = PVector.random2D().mult(speed);
    size = random(5, 9);
    phase = random(TWO_PI);
  }

  void update() {
    if (activity == 0) vel.rotate(random(-0.08, 0.08));               // walking wanders around the screen
    if (activity == 4) pos.add(random(-1.5, 1.5), random(-1.5, 1.5)); // games jitters quickly
    if (activity == 5) vel.rotate(random(-0.15, 0.15));               // gym bounces about randomly
    pos.add(vel);

    // wrap around the edges of the screen
    if (pos.x < 0) pos.x = width;
    if (pos.x > width) pos.x = 0;
    if (pos.y < 0) pos.y = height;
    if (pos.y > height) pos.y = 0;
  }

  void display() {
    float s = size;
    if (activity == 5) s = size * (1 + 0.5 * sin(frameCount * 0.2 + phase)); // gym dots pulse
    color c = activityCols[activity];
    noStroke();
    fill(red(c), green(c), blue(c), 40);
    circle(pos.x, pos.y, s * 3);        // makes them glow
    fill(red(c), green(c), blue(c), 200);
    circle(pos.x, pos.y, s);
  }
}

// ---------- helpers that read your text columns ----------

String clean(String s) {
  return (s == null) ? "" : trim(s);
}

int slotIndex(String t) {
  t = clean(t).toLowerCase();
  if (t.startsWith("morn")) return 0;
  if (t.startsWith("after") || t.startsWith("mid")) return 1;
  if (t.startsWith("even")) return 2;
  if (t.startsWith("night")) return 3;
  return -1;
}

int genreFamily(String g) {
  g = g.toLowerCase();
  if (g.equals("")) return 5;
  if (g.contains("hip") || g.contains("rap")) return 0;
  if (g.contains("r&b") || g.contains("soul")) return 1;
  if (g.contains("edm") || g.contains("trance") || g.contains("disco") || g.contains("electro")) return 2;
  if (g.contains("rock") || g.contains("alternative")) return 3;
  if (g.contains("jazz") || g.contains("vocal") || g.contains("acoustic") || g.contains("ballad")) return 4;
  return 5;
}

int activityIndex(String a) {
  a = clean(a).toLowerCase();
  if (a.startsWith("walk")) return 0;
  if (a.startsWith("train")) return 1;
  if (a.startsWith("bus")) return 2;
  if (a.startsWith("driv")) return 3;
  if (a.startsWith("video")) return 4;
  if (a.startsWith("gym")) return 5;
  return 0;
}

float moodLength(String m) {
  m = m.toLowerCase();
  if (m.contains("very upbeat")) return 260;
  if (m.contains("energised")) return 250;
  if (m.contains("excited")) return 230;
  if (m.contains("buoyant")) return 215;
  if (m.contains("upbeat")) return 200;
  if (m.contains("happy")) return 180;
  if (m.contains("relaxed")) return 150;
  if (m.contains("calm")) return 130;
  return 160;
}

// Saves a png image of the screen for when i submit my project
void keyPressed() {
  if (key == 's' || key == 'S') saveFrame("music-clock-####.png");
}
