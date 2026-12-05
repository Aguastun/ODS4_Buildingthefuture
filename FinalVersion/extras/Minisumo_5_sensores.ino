// MINISUMO - 5 sensores de proximidad
// Basado en el codigo de Max (Mini_basic_code.ino), adaptado para usar los 5 sensores del kit.
// Placa E-Robots + Arduino Nano + driver TB6612.

// ---------- PINES ----------
// Sensores de linea QTR-1A (analogicos: 0 a 1023)
const int QTR_IZQ = A2;
const int QTR_DER = A3;

// Sensores de proximidad JS40F (digitales)
const int PROX_IZQ       = 12;  // lado izquierdo
const int PROX_FRENTE_IZQ = A0; // VERIFICAR: pin libre de la placa
const int PROX_CENTRO    = 4;   // frente, centro
const int PROX_FRENTE_DER = A1; // VERIFICAR: pin libre de la placa
const int PROX_DER       = A5;  // lado derecho

const int ARRANQUE = 3;  // modulo de arranque

// Motores (TB6612): A = izquierdo, B = derecho
const int AIN1 = 8;
const int AIN2 = 7;
const int PWMA = 6;
const int BIN1 = 9;
const int BIN2 = 10;
const int PWMB = 11;

// ---------- AJUSTES ----------
const int LINEA_BLANCA = 50;  // 50 o menos = el sensor ve el borde blanco del dohyo
const int DETECTA = 1;        // VERIFICAR: que valor da el JS40F cuando ve al rival (1 o 0)
const int VEL_MAX = 255;      // velocidad maxima (PWM 0-255)
const int VEL_BUSCAR = 120;   // velocidad al girar buscando al rival

// ---------- MOVIMIENTOS ----------
// vel positiva = adelante, negativa = atras
void motores(int velIzq, int velDer) {
  digitalWrite(AIN1, velIzq >= 0 ? HIGH : LOW);
  digitalWrite(AIN2, velIzq >= 0 ? LOW : HIGH);
  analogWrite(PWMA, abs(velIzq));
  digitalWrite(BIN1, velDer >= 0 ? HIGH : LOW);
  digitalWrite(BIN2, velDer >= 0 ? LOW : HIGH);
  analogWrite(PWMB, abs(velDer));
}

void detener() {
  motores(0, 0);
}

bool ve(int pin) {
  return digitalRead(pin) == DETECTA;
}

// ---------- SETUP: se ejecuta una vez ----------
void setup() {
  Serial.begin(9600);
  pinMode(QTR_IZQ, INPUT);
  pinMode(QTR_DER, INPUT);
  pinMode(PROX_IZQ, INPUT);
  pinMode(PROX_FRENTE_IZQ, INPUT);
  pinMode(PROX_CENTRO, INPUT);
  pinMode(PROX_FRENTE_DER, INPUT);
  pinMode(PROX_DER, INPUT);
  pinMode(ARRANQUE, INPUT);
  pinMode(AIN1, OUTPUT);
  pinMode(AIN2, OUTPUT);
  pinMode(PWMA, OUTPUT);
  pinMode(BIN1, OUTPUT);
  pinMode(BIN2, OUTPUT);
  pinMode(PWMB, OUTPUT);
}

// ---------- LOOP: se repite sin parar ----------
void loop() {
  // 1. Si el modulo de arranque dice "alto", nos detenemos
  if (digitalRead(ARRANQUE) == 0) {
    detener();
    return;
  }

  // 2. Leer los sensores de linea
  int lineaIzq = analogRead(QTR_IZQ);
  int lineaDer = analogRead(QTR_DER);

  // 3. PRIMERO: no salirse del dohyo
  if (lineaIzq <= LINEA_BLANCA && lineaDer <= LINEA_BLANCA) {
    motores(-VEL_MAX, -VEL_MAX);   // atras
    delay(150);
    motores(-VEL_MAX, VEL_MAX);    // girar sobre su eje
    delay(150);
    return;
  }
  if (lineaIzq <= LINEA_BLANCA) {  // borde a la izquierda
    motores(-VEL_MAX, -VEL_MAX);
    delay(100);
    motores(VEL_MAX, -VEL_MAX);    // gira a la derecha
    delay(100);
    return;
  }
  if (lineaDer <= LINEA_BLANCA) {  // borde a la derecha
    motores(-VEL_MAX, -VEL_MAX);
    delay(100);
    motores(-VEL_MAX, VEL_MAX);    // gira a la izquierda
    delay(100);
    return;
  }

  // 4. Buscar y atacar al rival con los 5 sensores
  if (ve(PROX_CENTRO)) {
    motores(VEL_MAX, VEL_MAX);              // de frente: a toda velocidad
  } else if (ve(PROX_FRENTE_IZQ)) {
    motores(VEL_MAX / 2, VEL_MAX);          // un poco a la izquierda
  } else if (ve(PROX_FRENTE_DER)) {
    motores(VEL_MAX, VEL_MAX / 2);          // un poco a la derecha
  } else if (ve(PROX_IZQ)) {
    motores(-VEL_MAX, VEL_MAX);             // esta a un lado: giro rapido
  } else if (ve(PROX_DER)) {
    motores(VEL_MAX, -VEL_MAX);
  } else {
    motores(VEL_BUSCAR, -VEL_BUSCAR);       // nadie a la vista: girar buscando
  }
}
