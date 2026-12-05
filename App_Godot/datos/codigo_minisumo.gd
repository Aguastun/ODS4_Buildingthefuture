extends RefCounted
# CÓDIGO DEL MINISUMO
const ARCHIVO := "Minisumo_5_sensores.ino"
#Solamente fuardo lo qe debe de decir cada nodo de control
#Apoyo de IA: La IA me ayudo redactando los diccionarios, para que fueran mas legibles y faciles de editar, pero la logica seria la misma si la escribiera yo o la IA.
#la IA me apoyo haciendolo mas legible, agilizando el proceso de escritura sin infrigir en el proceso creativo y en el aprenddizaje y entendimiento de la app
const SECCIONES := [
	{"titulo": "1. Los pines", "lineas": "Líneas 1–25",
		"texto": "Aquí se dice en qué pin del Arduino está conectado cada cosa: 2 sensores de línea, 5 sensores de proximidad (izquierda, frente-izquierda, centro, frente-derecha y derecha), el módulo de arranque y los 2 motores. Cada motor usa 2 pines para la dirección y 1 para la velocidad."},
	{"titulo": "2. Ajustes", "lineas": "Líneas 27–31",
		"texto": "Números que se pueden cambiar sin tocar lo demás: cuándo el sensor de línea ve blanco, qué valor da el sensor de proximidad al ver al rival y qué tan rápido va el robot."},
	{"titulo": "3. Movimientos", "lineas": "Líneas 33–50",
		"texto": "motores(izquierdo, derecho) mueve las dos llantas: un número positivo es adelante, uno negativo es atrás y 255 es lo más rápido. Así el resto del código se lee fácil: motores(255, 255) es avanzar recto."},
	{"titulo": "4. setup()", "lineas": "Líneas 52–69",
		"texto": "Se ejecuta una sola vez al prender el robot: le dice al Arduino qué pines son entradas (sensores) y cuáles son salidas (motores)."},
	{"titulo": "5. Primero: no salirse", "lineas": "Líneas 83–104",
		"texto": "Lo más importante es no caerse del dohyo. Si un sensor de línea ve el borde blanco, el robot se echa para atrás y gira para regresar al centro, antes de pensar en atacar."},
	{"titulo": "6. Buscar y atacar", "lineas": "Líneas 106–120",
		"texto": "Revisa los 5 sensores en orden. Si el rival está enfrente, avanza a toda velocidad; si está un poco a un lado, corrige la dirección; si está totalmente a un lado, gira rápido hacia él; y si no ve a nadie, gira despacio buscándolo."},
]

const NOTAS_PROFESOR := [
	"Pines nuevos: los sensores de frente-izquierda y frente-derecha quedaron en A0 y A1. Hay que confirmar con Max a qué pines de la placa E-Robots se conectan.",
	"DETECTA (línea 29): en el código original los comentarios decían 0 y el código usaba 1. Pruébenlo con el sensor real y cambien solo ese número.",
	"Corregido respecto al original: el sensor derecho usaba 150 en vez de 50.",
	"Nuevo: si no ve a nadie, gira buscando (antes se quedaba quieto).",
	"Buen reto para el grupo: cambiar VEL_BUSCAR o los delay() y ver cómo cambia la estrategia.",
	"Seguridad: la batería LiPo se conecta al final y siempre con supervisión.",
]

const CODIGO := """// MINISUMO - 5 sensores de proximidad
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
"""
