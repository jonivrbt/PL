// =======================================================
// Perzeptron mit Delta-Regel + Visualisierung + Moduswahl
// Processing (Java Mode)
// Copy-Paste ready
// =======================================================
//
// Steuerung:
//   SPACE  -> Training pausieren / fortsetzen
//   R      -> Reset
//   N      -> ein Trainingsschritt
//   Mausklick oben rechts:
//            - DIAGONAL / GATES
//            - AND / OR / XOR
//
// Modi:
//   DIAGONAL -> ursprüngliche Darstellung:
//               Klasse 0 unten links, Klasse 1 oben rechts
//
//   GATES    -> logische Cluster für AND / OR / XOR
//
// Hinweis:
// - AND und OR sind linear separierbar -> lernbar
// - XOR ist nicht linear separierbar -> nicht perfekt lernbar
//
// Lernregel:
//   w(t+1)     = w(t) + eta * delta * x
//   theta(t+1) = theta(t) - eta * delta
//
// mit
//   delta = Y - y
// =======================================================

ArrayList<DataPoint> points;

float w1, w2;
float theta;

float eta = 0.01;   // Lernrate
int epoch = 0;
int stepCount = 0;
boolean training = true;

int currentIndex = 0;
int correctInEpoch = 0;
int totalInEpoch = 0;
float accuracy = 0;

DataPoint lastPoint = null;
int lastTarget = 0;
int lastOutput = 0;
int lastDelta = 0;

// ------------------------------
// Dataset / Mode selection
// ------------------------------
int currentMode = 0; // 0 = DIAGONAL, 1 = GATES
String[] modeNames = {"DIAGONAL", "GATES"};

int currentGate = 0; // 0 = AND, 1 = OR, 2 = XOR
String[] gateNames = {"AND", "OR", "XOR"};

void setup() {
  size(1000, 700);
  textFont(createFont("Arial", 16));
  smooth();
  initModel();
  generateData();
}

void draw() {
  background(245);

  drawTitle();
  drawTopRightButtons();
  drawCoordinateSystem();
  drawDecisionBoundary();
  drawPoints();
  drawHUD();
  drawLegend();

  if (training) {
    trainOneStep();
  }
}

void initModel() {
  w1 = random(-1, 1);
  w2 = random(-1, 1);
  theta = random(-0.5, 0.5);

  epoch = 0;
  stepCount = 0;
  currentIndex = 0;
  correctInEpoch = 0;
  totalInEpoch = 0;
  accuracy = 0;

  lastPoint = null;
  lastTarget = 0;
  lastOutput = 0;
  lastDelta = 0;
}

void resetAndRegenerate() {
  initModel();
  generateData();
}

void generateData() {
  points = new ArrayList<DataPoint>();

  if (currentMode == 0) {
    generateDiagonalData();
  } else {
    generateGateData();
  }

  java.util.Collections.shuffle(points);
}

// =======================================================
// DATA GENERATION
// =======================================================

void generateDiagonalData() {
  // Original style:
  // Klasse 0 unten links
  for (int i = 0; i < 35; i++) {
    float x1 = random(0.8, 4.3);
    float x2 = random(0.7, 4.1);
    points.add(new DataPoint(x1, x2, 0));
  }

  // Klasse 1 oben rechts
  for (int i = 0; i < 35; i++) {
    float x1 = random(5.8, 9.2);
    float x2 = random(5.6, 9.0);
    points.add(new DataPoint(x1, x2, 1));
  }

  // kleine Streuung
  for (int i = 0; i < points.size(); i++) {
    DataPoint p = points.get(i);
    p.x1 += random(-0.25, 0.25);
    p.x2 += random(-0.25, 0.25);
    p.x1 = constrain(p.x1, 0.3, 9.7);
    p.x2 = constrain(p.x2, 0.3, 9.7);
  }
}

void generateGateData() {
  int samplesPerCorner = 18;

  // Vier logische Ecken
  addLogicCluster(2.0, 2.0, logicLabel(0, 0), samplesPerCorner); // unten links
  addLogicCluster(2.0, 8.0, logicLabel(0, 1), samplesPerCorner); // oben links
  addLogicCluster(8.0, 2.0, logicLabel(1, 0), samplesPerCorner); // unten rechts
  addLogicCluster(8.0, 8.0, logicLabel(1, 1), samplesPerCorner); // oben rechts
}

int logicLabel(int a, int b) {
  if (currentGate == 0) {
    // AND
    return (a == 1 && b == 1) ? 1 : 0;
  } else if (currentGate == 1) {
    // OR
    return (a == 1 || b == 1) ? 1 : 0;
  } else {
    // XOR
    return (a != b) ? 1 : 0;
  }
}

void addLogicCluster(float centerX, float centerY, int label, int count) {
  for (int i = 0; i < count; i++) {
    float x1 = centerX + random(-0.7, 0.7);
    float x2 = centerY + random(-0.7, 0.7);

    x1 = constrain(x1, 0.3, 9.7);
    x2 = constrain(x2, 0.3, 9.7);

    points.add(new DataPoint(x1, x2, label));
  }
}

// =======================================================
// TRAINING
// =======================================================

void trainOneStep() {
  if (points.size() == 0) return;

  DataPoint p = points.get(currentIndex);

  float x1 = p.x1;
  float x2 = p.x2;
  int Y = p.label;

  int y = predict(x1, x2);
  int delta = Y - y;

  // Delta-Regel
  w1 = w1 + eta * delta * x1;
  w2 = w2 + eta * delta * x2;
  theta = theta - eta * delta;

  if (delta == 0) {
    correctInEpoch++;
  }
  totalInEpoch++;

  lastPoint = p;
  lastTarget = Y;
  lastOutput = y;
  lastDelta = delta;

  stepCount++;
  currentIndex++;

  if (currentIndex >= points.size()) {
    currentIndex = 0;
    epoch++;
    accuracy = (float)correctInEpoch / max(1, totalInEpoch);
    correctInEpoch = 0;
    totalInEpoch = 0;
    java.util.Collections.shuffle(points);
  }
}

int predict(float x1, float x2) {
  float sum = w1 * x1 + w2 * x2 - theta;
  return (sum >= 0) ? 1 : 0;
}

// =======================================================
// DRAWING
// =======================================================

void drawTitle() {
  fill(20);
  textAlign(LEFT, TOP);
  textSize(24);
  text("Perzeptron mit Delta-Regel", 30, 20);

  textSize(14);
  fill(80);
  text("Visualisierung des Lernprozesses und der Separationsgerade", 30, 55);
}

void drawTopRightButtons() {
  int buttonW = 95;
  int buttonH = 28;
  int gap = 10;

  int rightMargin = 30;
  int topY1 = 20;
  int topY2 = 58;

  // --------------------
  // Mode buttons
  // --------------------
  int totalModeWidth = 2 * buttonW + gap;
  int modeStartX = width - rightMargin - totalModeWidth;

  textAlign(CENTER, CENTER);
  textSize(13);

  for (int i = 0; i < 2; i++) {
    int x = modeStartX + i * (buttonW + gap);

    if (i == currentMode) {
      fill(0, 150, 255);
    } else {
      fill(220);
    }

    stroke(100);
    strokeWeight(1);
    rect(x, topY1, buttonW, buttonH, 8);

    fill(0);
    text(modeNames[i], x + buttonW/2, topY1 + buttonH/2);
  }

  // --------------------
  // Gate buttons
  // --------------------
  int totalGateWidth = 3 * buttonW + 2 * gap;
  int gateStartX = width - rightMargin - totalGateWidth;

  for (int i = 0; i < 3; i++) {
    int x = gateStartX + i * (buttonW + gap);

    if (i == currentGate) {
      fill(0, 150, 255);
    } else {
      fill(220);
    }

    stroke(100);
    strokeWeight(1);
    rect(x, topY2, buttonW, buttonH, 8);

    fill(0);
    text(gateNames[i], x + buttonW/2, topY2 + buttonH/2);
  }
}

void drawCoordinateSystem() {
  stroke(180);
  strokeWeight(1);

  float left = 70;
  float right = 670;
  float top = 120;
  float bottom = 650;

  for (int i = 0; i <= 10; i++) {
    float x = map(i, 0, 10, left, right);
    float y = map(i, 0, 10, bottom, top);

    line(x, top, x, bottom);
    line(left, y, right, y);
  }

  stroke(60);
  strokeWeight(2);
  line(left, bottom, right, bottom);
  line(left, bottom, left, top);

  fill(30);
  textSize(14);
  textAlign(CENTER, TOP);
  for (int i = 0; i <= 10; i++) {
    float x = map(i, 0, 10, left, right);
    text(i, x, bottom + 8);
  }

  textAlign(RIGHT, CENTER);
  for (int i = 0; i <= 10; i++) {
    float y = map(i, 0, 10, bottom, top);
    text(i, left - 8, y);
  }

  textAlign(CENTER, TOP);
  text("x₁", (left + right) / 2, bottom + 35);

  pushMatrix();
  translate(25, (top + bottom) / 2);
  rotate(-HALF_PI);
  text("x₂", 0, 0);
  popMatrix();
}

void drawPoints() {
  for (int i = 0; i < points.size(); i++) {
    DataPoint p = points.get(i);
    float sx = worldToScreenX(p.x1);
    float sy = worldToScreenY(p.x2);

    int pred = predict(p.x1, p.x2);

    // Ring = aktuelle Vorhersage
    noFill();
    stroke(pred == 1 ? color(0, 120, 255) : color(255, 120, 0));
    strokeWeight(2);
    ellipse(sx, sy, 18, 18);

    // Füllung = echte Klasse
    noStroke();
    if (p.label == 1) {
      fill(0, 120, 255, 180);
    } else {
      fill(255, 120, 0, 180);
    }
    ellipse(sx, sy, 12, 12);
  }

  if (lastPoint != null) {
    float sx = worldToScreenX(lastPoint.x1);
    float sy = worldToScreenY(lastPoint.x2);

    noFill();
    stroke(20, 200, 80);
    strokeWeight(3);
    ellipse(sx, sy, 30, 30);
  }
}

void drawDecisionBoundary() {
  stroke(20, 20, 20);
  strokeWeight(3);

  // w1*x1 + w2*x2 - theta = 0
  // => x2 = (theta - w1*x1)/w2
  if (abs(w2) > 0.0001) {
    float xA = 0;
    float yA = (theta - w1 * xA) / w2;

    float xB = 10;
    float yB = (theta - w1 * xB) / w2;

    line(worldToScreenX(xA), worldToScreenY(yA),
         worldToScreenX(xB), worldToScreenY(yB));
  } else if (abs(w1) > 0.0001) {
    float x = theta / w1;
    line(worldToScreenX(x), worldToScreenY(0),
         worldToScreenX(x), worldToScreenY(10));
  }

  // Normalenvektor
  float cx = worldToScreenX(5);
  float cy = worldToScreenY(5);

  stroke(120, 0, 180);
  strokeWeight(2);
  float scale = 30;
  line(cx, cy, cx + w1 * scale, cy - w2 * scale);

  fill(120, 0, 180);
  textAlign(LEFT, CENTER);
  text("Normalenvektor w", cx + w1 * scale + 8, cy - w2 * scale);
}

void drawHUD() {
  float panelX = 720;
  float panelY = 120;
  float panelW = 240;
  float panelH = 430;

  fill(255);
  stroke(210);
  strokeWeight(1);
  rect(panelX, panelY, panelW, panelH, 16);

  fill(20);
  textAlign(LEFT, TOP);
  textSize(20);
  text("Parameter", panelX + 20, panelY + 20);

  textSize(15);
  fill(50);

  text("Modus: " + modeNames[currentMode], panelX + 20, panelY + 55);
  if (currentMode == 1) {
    text("Gate: " + gateNames[currentGate], panelX + 20, panelY + 85);
  } else {
    text("Gate: -", panelX + 20, panelY + 85);
  }

  text("w₁ = " + nf(w1, 1, 4), panelX + 20, panelY + 120);
  text("w₂ = " + nf(w2, 1, 4), panelX + 20, panelY + 150);
  text("θ  = " + nf(theta, 1, 4), panelX + 20, panelY + 180);
  text("η  = " + nf(eta, 1, 3), panelX + 20, panelY + 210);

  text("Epoche: " + epoch, panelX + 20, panelY + 260);
  text("Schritt: " + stepCount, panelX + 20, panelY + 290);
  text("Genauigkeit: " + nf(accuracy * 100, 1, 1) + " %", panelX + 20, panelY + 320);

  fill(20);
  textSize(18);
  text("Letzter Trainingsschritt", panelX + 20, panelY + 365);

  textSize(15);
  fill(50);

  if (lastPoint != null) {
    text("x = (" + nf(lastPoint.x1, 1, 2) + ", " + nf(lastPoint.x2, 1, 2) + ")", panelX + 20, panelY + 400);
    text("Zielwert Y = " + lastTarget, panelX + 20, panelY + 430);
    text("Ausgabe y = " + lastOutput, panelX + 20, panelY + 460);
    text("Fehler δ = Y - y = " + lastDelta, panelX + 20, panelY + 490);
  } else {
    text("Noch kein Trainingsschritt", panelX + 20, panelY + 400);
  }

  float infoY = 575;
  fill(255);
  stroke(210);
  rect(720, infoY, 240, 75, 16);

  fill(30);
  textSize(14);
  text("SPACE: Start / Pause", 740, infoY + 14);
  text("R: Reset", 740, infoY + 34);
  text("N: Einzelschritt", 740, infoY + 54);
}

void drawLegend() {
  float x = 30;
  float y = 675;

  textAlign(LEFT, CENTER);
  textSize(14);

  noStroke();
  fill(255, 120, 0, 180);
  ellipse(x, y, 12, 12);
  fill(40);
  text("Klasse 0", x + 15, y);

  fill(0, 120, 255, 180);
  ellipse(x + 110, y, 12, 12);
  fill(40);
  text("Klasse 1", x + 125, y);

  noFill();
  stroke(20, 200, 80);
  strokeWeight(3);
  ellipse(x + 250, y, 22, 22);
  fill(40);
  noStroke();
  text("aktueller Trainingspunkt", x + 270, y);
}

// =======================================================
// COORDINATE MAPPING
// =======================================================

float worldToScreenX(float x) {
  return map(x, 0, 10, 70, 670);
}

float worldToScreenY(float y) {
  return map(y, 0, 10, 650, 120);
}

// =======================================================
// INPUT
// =======================================================

void mousePressed() {
  int buttonW = 95;
  int buttonH = 28;
  int gap = 10;

  int rightMargin = 30;
  int topY1 = 20;
  int topY2 = 58;

  // Mode buttons
  int totalModeWidth = 2 * buttonW + gap;
  int modeStartX = width - rightMargin - totalModeWidth;

  for (int i = 0; i < 2; i++) {
    int x = modeStartX + i * (buttonW + gap);
    if (mouseX > x && mouseX < x + buttonW && mouseY > topY1 && mouseY < topY1 + buttonH) {
      currentMode = i;
      resetAndRegenerate();
      return;
    }
  }

  // Gate buttons
  int totalGateWidth = 3 * buttonW + 2 * gap;
  int gateStartX = width - rightMargin - totalGateWidth;

  for (int i = 0; i < 3; i++) {
    int x = gateStartX + i * (buttonW + gap);
    if (mouseX > x && mouseX < x + buttonW && mouseY > topY2 && mouseY < topY2 + buttonH) {
      currentGate = i;
      if (currentMode == 1) {
        resetAndRegenerate();
      }
      return;
    }
  }
}

void keyPressed() {
  if (key == ' ') {
    training = !training;
  } else if (key == 'r' || key == 'R') {
    resetAndRegenerate();
  } else if (key == 'n' || key == 'N') {
    trainOneStep();
  }
}

// =======================================================
// DATA CLASS
// =======================================================

class DataPoint {
  float x1, x2;
  int label;

  DataPoint(float x1, float x2, int label) {
    this.x1 = x1;
    this.x2 = x2;
    this.label = label;
  }
}
