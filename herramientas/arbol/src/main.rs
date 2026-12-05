// arbol — complemento de zellij para las sesiones de pantalla (PANT1, PANT2): en cada mitad, una fila con los grupos arriba y, a la
// izquierda, una columna con el árbol de conversaciones del grupo que enseña esa mitad (canales, hilos y subhilos con ├ └).
// Un solo complemento con DOS instancias por mitad, según la clave «parte» del plano:
//   · «fila»: los grupos con su punto. Clic en un grupo, o la tubería «grupo» (Opción 1-8, Ctrl+Opción ←/→), lleva ESTA mitad a ese
//     grupo con pant-ir.py. A la derecha, «● ETIQUETA» cuando su mitad tiene el foco.
//   · «columna»: el árbol del grupo de ESTA mitad. El área abierta, siempre desplegada (▾ y sus ├ └); las demás, plegadas (▸, su punto
//     más urgente y cuántas conversaciones más tiene). La conversación abierta, resaltada con el color «activa». Clic en una
//     conversación: va a ella; clic en un área plegada: a la conversación en la que estaba esta mitad en esa área. Si no cabe de alto,
//     se desplaza para que se vea la abierta, y la rueda lo mueve (hasta que se cambie de conversación). La tubería «nav»
//     (Opción ←/→ y Opción ↑/↓) cambia de área o de conversación.
// Moverse dentro del grupo solo mueve a ESTA mitad: la columna escribe en su visor (write_to_pane_id) k veces Opción → u Opción ←
// (GoToNextTab / GoToPreviousTab en config-interior.kdl, la configuración de las sesiones de grupo), por el camino más corto.
// EL ANCHO: la raya entre la columna y la conversación se arrastra con el ratón. Lo hace zellij solo (clic izquierdo sin teclas en un
// panel fijo, en zellij 0.45.1), y por eso la columna va en tanto por ciento en el plano: los paneles de ancho fijo no se pueden
// arrastrar. La columna ve su ancho y el de la pantalla y, cuando cambia y se queda quieto 1,2 s, guarda la proporción con
// pant-ancho.py en ~/.local/state/agentes-pantallas/<PANT>/ancho-<mitad>; pantalla-kdl.py hace el plano con ese tanto por ciento al
// crear la sesión de pantalla.
// Teclas de reserva (tubería «ancho», Opción - / Opción +): cambian el ancho de la columna de la mitad con el foco por su borde
// derecho y sin invertir en los bordes (así nunca toca la raya del medio); zellij mueve de 5 % en 5 % de la pantalla.
//
// Configuración (en el plano KDL, dentro de plugin location="file:…/arbol.wasm" { … }):
//   mitad       «izquierda» o «derecha»; con otro valor, el complemento se queda quieto y lo avisa.
//   pantalla    PANT1 o PANT2 (de serie, PANT1).
//   parte       «fila» o «columna» (de serie, columna).
//   pant_ir     ruta de pant-ir.py: la fila la necesita para cambiar de grupo. Sin ella no se lanza nada y se avisa.
//   pant_ancho  ruta de pant-ancho.py: la columna la necesita para guardar el ancho. Sin ella el ancho no se guarda y se avisa.
//   python      intérprete con el que se lanzan los dos anteriores (de serie, /usr/bin/python3).
//   etiqueta    texto a la derecha de la fila.
//   fondo, activa, texto_activa, gris_a, gris_b, texto, texto_etiqueta, texto_plegada, texto_aviso: colores de la paleta de 256.
// Los avisos salen en el registro de zellij (los eprintln!) y, si cabe, en la propia fila o columna.
//
// Datos: por tuberías que manda pant-mitad.py con «zellij pipe», a todas las instancias (de otro origen no se aceptan):
//   grupos   rótulo|sesión|punto;rótulo|sesión|punto…
//   mitades  izquierda=sesión;derecha=sesión (qué sesión de grupo enseña cada mitad)
//   vista    mitad⏎sesión⏎posición abierta⏎ y una línea por pestaña: pos⇥área⇥rótulo⇥punto⇥k[⇥rótulo del plano, con su sangría]
//            (posiciones de 0 a 999, 1000 pestañas como mucho; la abierta, solo si está en la lista)
// Teclas: por MessagePlugin desde los atajos de la configuración de pantalla (de otro origen no se aceptan):
//   foco     el foco pasa a la otra mitad (solo informa: quién tiene el foco lo dice PaneUpdate)
//   nav      area-sig, area-ant, conv-sig o conv-ant
//   ancho    + o -
//   grupo    sig, ant o un número de 1 a n
// Los textos se pintan sin caracteres de control ni de formato (bidi, anchura cero).
use std::collections::BTreeMap;
use unicode_width::{UnicodeWidthChar, UnicodeWidthStr};
use zellij_tile::prelude::*;

#[derive(Clone)]
struct Pest {
    pos: usize,
    area: String,
    rot: String,
    crudo: String,
    punto: String,
    k: u8,
}

#[derive(Clone, PartialEq)]
enum Parte {
    Fila,
    Columna,
}

#[derive(Clone)]
enum Accion {
    Grupo(usize),
    Area(String),
    Pos(usize),
    Subir,
    Bajar,
}

#[derive(Clone, Copy, PartialEq)]
enum Estilo {
    Activa,
    Desplegada,
    Plegada,
    Normal,
    Aviso,
}

struct Arbol {
    mitad: String,
    pantalla: String,
    parte: Parte,
    pant_ir: String,    // ruta de pant-ir.py (clave «pant_ir»); vacía = no configurada
    pant_ancho: String, // ruta de pant-ancho.py (clave «pant_ancho»); vacía = no configurada
    python: String,
    aviso: String, // lo que falta en la configuración, para enseñarlo en pantalla
    grupos: Vec<(String, String, String)>, // (rótulo, sesión, punto)
    donde: BTreeMap<String, String>,       // mitad → sesión
    vista: Vec<Pest>,
    vista_ses: String,
    actual: Option<usize>,
    recuerdo: BTreeMap<(String, String), usize>,
    visor: Option<u32>,
    no_seleccionable: bool, // ya se hizo set_selectable(false): al llegar la respuesta a los permisos o el primer dato
    pendiente: i64,
    zonas: Vec<(usize, usize, usize, Accion)>, // (fila, x0, x1, acción)
    enfocada: bool,
    etiqueta: String,
    // columna: desplazamiento
    desde: usize,
    manual: bool,
    vista_abierta: Option<usize>,
    // columna: el ancho
    yo: Option<u32>,
    pantalla_cols: usize, // columnas de la pantalla entera (TabUpdate: viewport_columns de la pestaña activa)
    pantalla_cambio: bool,  // la pantalla cambió de tamaño (otra ventana, o la sesión sin cliente): el ancho nuevo no lo ha puesto nadie a mano
    pantalla_al_programar: usize,
    guardado: Option<f64>,
    por_guardar: Option<f64>,
    esperas: u32,
    // colores (256)
    fondo: u8,
    activa: u8,
    texto_activa: u8,
    gris_a: u8,
    gris_b: u8,
    texto: u8,
    texto_etiqueta: u8,
    texto_plegada: u8,
    texto_aviso: u8,
}

impl Default for Arbol {
    fn default() -> Self {
        Arbol {
            mitad: String::new(),
            pantalla: "PANT1".into(),
            parte: Parte::Columna,
            pant_ir: String::new(),
            pant_ancho: String::new(),
            python: "/usr/bin/python3".into(),
            aviso: String::new(),
            grupos: Vec::new(),
            donde: BTreeMap::new(),
            vista: Vec::new(),
            vista_ses: String::new(),
            actual: None,
            recuerdo: BTreeMap::new(),
            visor: None,
            no_seleccionable: false,
            pendiente: 0,
            zonas: Vec::new(),
            enfocada: false,
            etiqueta: String::new(),
            desde: 0,
            manual: false,
            vista_abierta: None,
            yo: None,
            pantalla_cols: 0,
            pantalla_cambio: false,
            pantalla_al_programar: 0,
            guardado: None,
            por_guardar: None,
            esperas: 0,
            fondo: 16,
            activa: 22,
            texto_activa: 255,
            gris_a: 238,
            gris_b: 240,
            texto: 250,
            texto_etiqueta: 250,
            texto_plegada: 245,
            texto_aviso: 242,
        }
    }
}

register_plugin!(Arbol);

fn color(c: &BTreeMap<String, String>, clave: &str, defecto: u8) -> u8 {
    c.get(clave).and_then(|v| v.trim().parse().ok()).unwrap_or(defecto)
}

// Caracteres que no se pintan nunca: los de control (C0, DEL y C1) y los de formato (Cf: marcas bidi, anchura cero, guion blando…).
// Con ellos, un rótulo podría mover el cursor o desordenar la columna y lo que cae bajo cada clic.
fn invisible(ch: char) -> bool {
    ch.is_control()
        || matches!(ch as u32,
            0x00AD | 0x0600..=0x0605 | 0x061C | 0x06DD | 0x070F | 0x0890..=0x0891 | 0x08E2 | 0x180E | 0x200B..=0x200F
            | 0x202A..=0x202E | 0x2060..=0x2064 | 0x2066..=0x206F | 0xFEFF | 0xFFF9..=0xFFFB | 0x110BD | 0x110CD
            | 0x13430..=0x1343F | 0x1BCA0..=0x1BCA3 | 0x1D173..=0x1D17A | 0xE0001 | 0xE0020..=0xE007F)
}

fn sin_invisibles(s: &str) -> String {
    s.chars().filter(|ch| !invisible(*ch)).collect()
}

fn limpio(s: &str) -> String {
    sin_invisibles(s).trim().to_string()
}

fn sin_control(s: &str) -> String {
    sin_invisibles(s).trim_end().to_string()
}

// La vecina de «i» en un ciclo de «n» (hacia delante o hacia atrás), con las cuentas comprobadas: None si n es 0 o algo se desborda.
fn vecino(i: usize, n: usize, adelante: bool) -> Option<usize> {
    if adelante {
        i.checked_add(1)?.checked_rem(n)
    } else {
        i.checked_add(n)?.checked_sub(1)?.checked_rem(n)
    }
}

// ¿Es esta la orden del visor de «mitad»? Por palabras: un guion pant-mitad.py (con su ruta, quizá entre comillas) y justo detrás la mitad.
fn es_visor(orden: &str, mitad: &str) -> bool {
    let t: Vec<&str> = orden.split_whitespace().collect();
    t.windows(2).any(|w| {
        let guion = w[0].trim_matches(|c| c == '\'' || c == '"');
        (guion == "pant-mitad.py" || guion.ends_with("/pant-mitad.py")) && w[1] == mitad
    })
}

fn punto_de_k(k: u8) -> &'static str {
    match k {
        5 => "🔴",
        4 => "🟢",
        3 => "🟡",
        2 => "🟢",
        1 => "🔵",
        _ => "",
    }
}

fn ancho(s: &str) -> usize {
    UnicodeWidthStr::width(s)
}

// Corta «s» a «w» columnas, con «…» al final si no cabe.
fn corta(s: &str, w: usize) -> String {
    if ancho(s) <= w {
        return s.to_string();
    }
    if w == 0 {
        return String::new();
    }
    let mut out = String::new();
    let mut usado = 0usize;
    for ch in s.chars() {
        let cw = UnicodeWidthChar::width(ch).unwrap_or(0);
        if usado + cw > w - 1 {
            break;
        }
        out.push(ch);
        usado += cw;
    }
    out.push('…');
    out
}

const SIG: &[u8] = b"\x1b[1;3C"; // Opción → = GoToNextTab (config-interior.kdl)
const ANT: &[u8] = b"\x1b[1;3D"; // Opción ← = GoToPreviousTab
const ESPERA_GUARDAR: f64 = 1.2;
const POS_MAX: usize = 999; // la posición de pestaña más alta que se acepta por la tubería «vista»
const PESTANAS_MAX: usize = 1000; // y cuántas pestañas como mucho

impl Arbol {
    fn mia(&self) -> String {
        self.donde.get(&self.mitad).cloned().unwrap_or_default()
    }

    fn areas(&self) -> Vec<String> {
        let mut v: Vec<String> = Vec::new();
        for p in &self.vista {
            if !v.contains(&p.area) {
                v.push(p.area.clone());
            }
        }
        v
    }

    fn area_actual(&self) -> Option<String> {
        let a = self.actual?;
        self.vista.iter().find(|p| p.pos == a).map(|p| p.area.clone())
    }

    fn ir_grupo(&mut self, i: usize) {
        if let Some((_, ses, _)) = self.grupos.get(i) {
            let ses = ses.clone();
            if ses.is_empty() || ses == self.mia() || self.mitad.is_empty() {
                return;
            }
            if self.pant_ir.is_empty() {
                // Sin la ruta de pant-ir.py no hay con qué mover la mitad: no se lanza nada y se dice.
                eprintln!("arbol {}: falta la clave pant_ir en el plano; no se cambia a {}", self.mitad, ses);
                self.aviso = "⚠ falta pant_ir".into();
                return;
            }
            let mut ctx = BTreeMap::new();
            ctx.insert("pant-ir".to_string(), ses.clone());
            run_command(&[self.python.as_str(), "-I", &self.pant_ir, &self.mitad, &ses, "--pantalla", &self.pantalla], ctx);
            self.donde.insert(self.mitad.clone(), ses); // en verde ya: pant-mitad.py lo confirma al engancharse
        }
    }

    // Lleva a ESTA mitad a la pestaña de posición «destino»: k veces Opción → o Opción ← en su visor, por el camino más corto.
    // Las cuentas van comprobadas (con datos raros ni se desbordan ni dividen por cero) y nunca hay más pasos pendientes que pestañas.
    fn ir_pos(&mut self, destino: usize) {
        let (Some(a), Some(v)) = (self.actual, self.visor) else { return };
        if a == destino || !self.vista.iter().any(|p| p.pos == destino) {
            return;
        }
        let Some(n) = self.vista.iter().map(|p| p.pos).max().and_then(|m| m.checked_add(1)) else { return };
        let adelante = destino.checked_add(n).and_then(|x| x.checked_sub(a)).and_then(|x| x.checked_rem(n));
        let atras = a.checked_add(n).and_then(|x| x.checked_sub(destino)).and_then(|x| x.checked_rem(n));
        let (Some(adelante), Some(atras)) = (adelante, atras) else { return };
        let (Ok(ni), Ok(tope)) = (i64::try_from(n), i64::try_from(self.vista.len())) else { return };
        let paso: i64 = if adelante <= atras { adelante as i64 } else { -(atras as i64) };
        // Lo que ya quedaba más este paso, reducido a la vuelta más corta (n pasos dejan en la misma pestaña) y con el tope.
        let Some(total) = self.pendiente.checked_add(paso).and_then(|t| t.checked_rem_euclid(ni)) else { return };
        let total = if total > ni / 2 { total - ni } else { total };
        let total = total.clamp(-tope, tope);
        eprintln!("arbol {}: ir de {} a {} ({} pasos, visor terminal_{}, enfocada {})", self.mitad, a, destino, total, v, self.enfocada);
        let estaba_quieta = self.pendiente == 0;
        self.pendiente = total;
        if estaba_quieta {
            self.un_paso(v);
        }
        self.actual = Some(destino);
        if let Some(p) = self.vista.iter().find(|p| p.pos == destino) {
            self.recuerdo.insert((self.vista_ses.clone(), p.area.clone()), destino);
        }
    }

    // Una pulsación (Opción → u Opción ←) en el visor y, si quedan, el siguiente tic en 20 ms.
    fn un_paso(&mut self, v: u32) {
        if self.pendiente == 0 {
            return;
        }
        let tecla = if self.pendiente > 0 { SIG } else { ANT };
        write_to_pane_id(tecla.to_vec(), PaneId::Terminal(v));
        self.pendiente -= self.pendiente.signum();
        if self.pendiente != 0 {
            set_timeout(0.02);
        }
    }

    fn ir_area(&mut self, area: &str) {
        let destino = self
            .recuerdo
            .get(&(self.vista_ses.clone(), area.to_string()))
            .copied()
            .filter(|d| self.vista.iter().any(|p| p.pos == *d && p.area == area))
            .or_else(|| self.vista.iter().find(|p| p.area == area).map(|p| p.pos));
        if let Some(d) = destino {
            self.ir_pos(d);
        }
    }

    fn nav(&mut self, que: &str) {
        let Some(aa) = self.area_actual() else { return };
        match que {
            "area-sig" | "area-ant" => {
                let ar = self.areas();
                if let Some(i) = ar.iter().position(|x| *x == aa) {
                    if let Some(destino) = vecino(i, ar.len(), que == "area-sig").and_then(|j| ar.get(j)).cloned() {
                        self.ir_area(&destino);
                    }
                }
            }
            "conv-sig" | "conv-ant" => {
                let cs: Vec<usize> = self.vista.iter().filter(|p| p.area == aa).map(|p| p.pos).collect();
                if let (Some(a), false) = (self.actual, cs.is_empty()) {
                    if let Some(i) = cs.iter().position(|x| *x == a) {
                        // da la vuelta dentro del área
                        if let Some(&d) = vecino(i, cs.len(), que == "conv-sig").and_then(|j| cs.get(j)) {
                            self.ir_pos(d);
                        }
                    }
                }
            }
            _ => {}
        }
    }

    // Teclas de reserva del ancho (Opción - / Opción +): la columna crece o mengua por su borde derecho, sin invertir en los bordes.
    fn cambia_ancho(&mut self, mas: bool) {
        let Some(yo) = self.yo else { return };
        let estrategia = ResizeStrategy {
            resize: if mas { Resize::Increase } else { Resize::Decrease },
            direction: Some(Direction::Right),
            invert_on_boundaries: false,
        };
        eprintln!("arbol {}: ancho {}", self.mitad, if mas { "+" } else { "-" });
        resize_pane_with_id(estrategia, PaneId::Plugin(yo));
    }

    // (columna) En cada render: el ancho de la columna (con su raya) en tanto por ciento de la PANTALLA, que es lo que entiende el plano
    // (en zellij 0.45.1, el size="N%" de un panel anidado es sobre la pantalla entera). Zellij no manda PaneUpdate al arrastrar la raya,
    // pero sí vuelve a pintar la columna con su ancho nuevo: por eso se mira aquí. Si ha cambiado de verdad, se guarda cuando se quede quieto.
    fn mira_ancho(&mut self, columnas: usize) {
        if self.pantalla_cols < 100 || columnas == 0 {
            return; // sesión recién creada sin cliente (80 columnas o así): el redondeo engaña
        }
        let r = ((columnas + 1) as f64) * 100.0 / (self.pantalla_cols as f64);
        if !(3.0..=90.0).contains(&r) {
            return; // un tamaño de paso (p. ej. sin cliente): ni se guarda ni sirve de referencia
        }
        if self.pantalla_cambio {
            // La pantalla cambió de tamaño: la columna cambia con ella, pero no porque alguien arrastre la raya. Nueva referencia y nada más.
            self.pantalla_cambio = false;
            self.guardado = Some(r);
            self.por_guardar = None;
            return;
        }
        match self.guardado {
            None => self.guardado = Some(r), // la del plano, que ya está guardada
            Some(g) if (r - g).abs() >= 0.4 => {
                if self.por_guardar.map_or(true, |p| (p - r).abs() > 0.01) {
                    self.por_guardar = Some(r);
                    self.pantalla_al_programar = self.pantalla_cols;
                    self.esperas = self.esperas.saturating_add(1);
                    set_timeout(ESPERA_GUARDAR);
                }
            }
            _ => self.por_guardar = None,
        }
    }

    fn guarda_ancho(&mut self) {
        if self.pantalla_cols != self.pantalla_al_programar {
            self.por_guardar = None; // la pantalla cambió mientras esperaba: no lo ha movido nadie a mano
            return;
        }
        if let Some(r) = self.por_guardar.take() {
            if self.mitad.is_empty() {
                // mitad no válida (ya avisado al cargar): no se guarda nada
            } else if self.pant_ancho.is_empty() {
                // Sin la ruta de pant-ancho.py no se lanza nada; se toma como referencia para no repetir el aviso con el mismo ancho.
                eprintln!("arbol {} {}: falta la clave pant_ancho en el plano; el ancho {:.1} % no se guarda", self.pantalla, self.mitad, r);
            } else {
                let mut ctx = BTreeMap::new();
                ctx.insert("pant-ancho".to_string(), format!("{:.1}", r));
                run_command(&[self.python.as_str(), "-I", &self.pant_ancho, &self.pantalla, &self.mitad, &format!("{:.1}", r)], ctx);
                eprintln!("arbol {} {}: ancho guardado {:.1} %", self.pantalla, self.mitad, r);
            }
            self.guardado = Some(r);
        }
    }

    // Una fila de fichas « texto » con fondo; devuelve la línea y las zonas (x0, x1, índice).
    fn fichas(&self, nombres: &[(String, bool)], columnas: usize) -> (String, Vec<(usize, usize, usize)>, usize) {
        let mut linea = String::new();
        let mut usado = 0usize;
        let mut zonas = Vec::new();
        if columnas > 0 {
            linea.push_str(&format!("\x1b[48;5;{}m ", self.fondo));
            usado += 1;
        }
        let mut alterna = 0usize;
        for (i, (nombre, activa)) in nombres.iter().enumerate() {
            let ficha = format!(" {} ", nombre);
            let w = ancho(&ficha);
            let sep = if i > 0 { 1 } else { 0 };
            if usado + sep + w > columnas {
                break;
            }
            if sep == 1 {
                linea.push_str(&format!("\x1b[48;5;{}m ", self.fondo));
                usado += 1;
            }
            let (fondo, texto, negrita) = if *activa {
                (self.activa, self.texto_activa, true)
            } else {
                alterna += 1;
                (if alterna % 2 == 1 { self.gris_a } else { self.gris_b }, self.texto, false)
            };
            linea.push_str(&format!("\x1b[48;5;{}m\x1b[38;5;{}m{}{}\x1b[22m", fondo, texto, if negrita { "\x1b[1m" } else { "" }, ficha));
            zonas.push((usado, usado + w, i));
            usado += w;
        }
        (linea, zonas, usado)
    }

    fn rellena(&self, linea: &mut String, usado: usize, columnas: usize, der: &str) {
        let ancho_der = if der.is_empty() { 0 } else { ancho(der) + 1 };
        if ancho_der > 0 && usado + ancho_der + 1 <= columnas {
            let hueco = columnas - usado - ancho_der;
            linea.push_str(&format!("\x1b[48;5;{}m{}\x1b[38;5;{}m{} ", self.fondo, " ".repeat(hueco), self.texto_etiqueta, der));
        } else if usado < columnas {
            linea.push_str(&format!("\x1b[48;5;{}m{}", self.fondo, " ".repeat(columnas - usado)));
        }
        linea.push_str("\x1b[0m");
    }

    // (columna) Las líneas del árbol: (izquierda, derecha, estilo, acción). La derecha (punto y cuántas más) no se corta.
    fn lineas(&self) -> Vec<(String, String, Estilo, Accion)> {
        let aa = self.area_actual();
        let mut out = Vec::new();
        for a in self.areas() {
            let cs: Vec<&Pest> = self.vista.iter().filter(|p| p.area == a).collect();
            let Some(cabeza) = cs.first() else { continue };
            if aa.as_deref() == Some(a.as_str()) {
                for (i, p) in cs.iter().enumerate() {
                    let pt = if !p.punto.is_empty() { p.punto.clone() } else { punto_de_k(p.k).to_string() };
                    let (izq, estilo) = if i == 0 {
                        (format!(" ▾ {}", p.rot), Estilo::Desplegada)
                    } else {
                        (format!("   {}", if p.crudo.is_empty() { &p.rot } else { &p.crudo }), Estilo::Normal)
                    };
                    let estilo = if Some(p.pos) == self.actual { Estilo::Activa } else { estilo };
                    out.push((izq, pt, estilo, Accion::Pos(p.pos)));
                }
            } else {
                let k = cs.iter().map(|p| p.k).max().unwrap_or(0);
                let pt = punto_de_k(k);
                let mas = if cs.len() > 1 { format!("({})", cs.len() - 1) } else { String::new() };
                let der = match (pt.is_empty(), mas.is_empty()) {
                    (true, true) => String::new(),
                    (false, true) => pt.to_string(),
                    (true, false) => mas,
                    (false, false) => format!("{} {}", pt, mas),
                };
                out.push((format!(" ▸ {}", cabeza.rot), der, Estilo::Plegada, Accion::Area(a.clone())));
            }
        }
        out
    }

    fn pinta_linea(&self, izq: &str, der: &str, estilo: Estilo, w: usize) -> String {
        let texto = if der.is_empty() {
            corta(izq, w)
        } else if ancho(izq) + 1 + ancho(der) <= w {
            format!("{} {}", izq, der)
        } else if ancho(der) + 3 <= w {
            format!("{} {}", corta(izq, w - 1 - ancho(der)), der)
        } else {
            corta(&format!("{} {}", izq, der), w)
        };
        let resto = w.saturating_sub(ancho(&texto));
        let (fondo, frente, negrita) = match estilo {
            Estilo::Activa => (self.activa, self.texto_activa, true),
            Estilo::Desplegada => (self.fondo, 255, true),
            Estilo::Plegada => (self.fondo, self.texto_plegada, false),
            Estilo::Normal => (self.fondo, self.texto, false),
            Estilo::Aviso => (self.fondo, self.texto_aviso, false),
        };
        format!(
            "\x1b[48;5;{}m\x1b[38;5;{}m{}{}{}\x1b[0m",
            fondo,
            frente,
            if negrita { "\x1b[1m" } else { "" },
            texto,
            " ".repeat(resto)
        )
    }

    fn pinta_fila(&mut self, filas: usize, columnas: usize) {
        let mia = self.mia();
        let g: Vec<(String, bool)> = self
            .grupos
            .iter()
            .map(|(r, s, p)| (if p.is_empty() { r.clone() } else { format!("{} {}", r, p) }, !mia.is_empty() && *s == mia))
            .collect();
        let (mut l0, z0, u0) = self.fichas(&g, columnas);
        for (a, b, i) in z0 {
            self.zonas.push((0, a, b, Accion::Grupo(i)));
        }
        let mut der = match (self.enfocada, self.etiqueta.is_empty()) {
            (true, true) => "●".to_string(),
            (true, false) => format!("● {}", self.etiqueta),
            (false, _) => self.etiqueta.clone(),
        };
        if !self.aviso.is_empty() {
            der = if der.is_empty() { self.aviso.clone() } else { format!("{}  {}", self.aviso, der) };
        }
        self.rellena(&mut l0, u0, columnas, &der);
        let mut salida = vec![l0];
        for _ in 1..filas {
            salida.push(format!("\x1b[48;5;{}m{}\x1b[0m", self.fondo, " ".repeat(columnas)));
        }
        print!("{}", salida.join("\n"));
    }

    fn pinta_columna(&mut self, filas: usize, columnas: usize) {
        let ls = self.lineas();
        let n = ls.len();
        if self.actual != self.vista_abierta {
            self.vista_abierta = self.actual;
            self.manual = false; // se ha cambiado de conversación: vuelve a seguir a la abierta
        }
        let ia = ls.iter().position(|(_, _, e, _)| *e == Estilo::Activa);
        // ventana: «↑ n más» arriba si hay líneas por encima y «↓ n más» abajo si hay por debajo
        let ventana = |desde: usize| -> (bool, usize, bool) {
            if n <= filas {
                return (false, n, false);
            }
            let arriba = desde > 0;
            let mut cap = filas.saturating_sub(arriba as usize);
            let abajo = desde + cap < n;
            if abajo {
                cap = cap.saturating_sub(1);
            }
            (arriba, cap.max(1), abajo)
        };
        if n <= filas {
            self.desde = 0;
        } else {
            for _ in 0..4 {
                let (_, cap, _) = ventana(self.desde);
                if !self.manual {
                    if let Some(i) = ia {
                        if i < self.desde {
                            self.desde = i;
                        } else if i >= self.desde + cap {
                            self.desde = i + 1 - cap;
                        }
                    }
                }
                self.desde = self.desde.min(n.saturating_sub(cap));
            }
        }
        let (arriba, cap, abajo) = ventana(self.desde);
        let mut salida: Vec<String> = Vec::new();
        if arriba {
            salida.push(self.pinta_linea(&format!(" ↑ {} más", self.desde), "", Estilo::Aviso, columnas));
            self.zonas.push((salida.len() - 1, 0, columnas, Accion::Subir));
        }
        for (izq, der, estilo, acc) in ls.iter().skip(self.desde).take(cap) {
            salida.push(self.pinta_linea(izq, der, *estilo, columnas));
            self.zonas.push((salida.len() - 1, 0, columnas, acc.clone()));
        }
        if abajo {
            let quedan = n - (self.desde + cap);
            salida.push(self.pinta_linea(&format!(" ↓ {} más", quedan), "", Estilo::Aviso, columnas));
            self.zonas.push((salida.len() - 1, 0, columnas, Accion::Bajar));
        }
        // Lo que falta en la configuración, en la última fila si queda sitio (si no, solo en el registro).
        if !self.aviso.is_empty() && salida.len() < filas {
            while salida.len() + 1 < filas {
                salida.push(format!("\x1b[48;5;{}m{}\x1b[0m", self.fondo, " ".repeat(columnas)));
            }
            salida.push(self.pinta_linea(&format!(" {}", self.aviso), "", Estilo::Aviso, columnas));
        }
        while salida.len() < filas {
            salida.push(format!("\x1b[48;5;{}m{}\x1b[0m", self.fondo, " ".repeat(columnas)));
        }
        salida.truncate(filas);
        print!("{}", salida.join("\n"));
    }

    fn desplaza(&mut self, abajo: bool, cuanto: usize) {
        self.manual = true;
        if abajo {
            self.desde = self.desde.saturating_add(cuanto); // pinta_columna lo limita
        } else {
            self.desde = self.desde.saturating_sub(cuanto);
        }
    }
}

impl ZellijPlugin for Arbol {
    fn load(&mut self, c: BTreeMap<String, String>) {
        let mitad = c.get("mitad").map(|s| limpio(s)).unwrap_or_default();
        if let Some(p) = c.get("pantalla") {
            self.pantalla = limpio(p).to_uppercase();
        }
        self.parte = if c.get("parte").map(|p| limpio(p)) == Some("fila".to_string()) { Parte::Fila } else { Parte::Columna };
        if let Some(r) = c.get("pant_ir") {
            self.pant_ir = limpio(r);
        }
        if let Some(r) = c.get("pant_ancho") {
            self.pant_ancho = limpio(r);
        }
        if let Some(r) = c.get("python").map(|r| limpio(r)).filter(|r| !r.is_empty()) {
            self.python = r;
        }
        // Cada parte necesita su ruta: la fila, pant_ir (cambiar de grupo); la columna, pant_ancho (guardar el ancho).
        if self.parte == Parte::Fila && self.pant_ir.is_empty() {
            eprintln!("arbol {} fila: falta la clave pant_ir en el plano; la fila no podrá cambiar de grupo", mitad);
            self.aviso = "⚠ falta pant_ir".into();
        }
        if self.parte == Parte::Columna && self.pant_ancho.is_empty() {
            eprintln!("arbol {} columna: falta la clave pant_ancho en el plano; el ancho no se guardará", mitad);
            self.aviso = "⚠ falta pant_ancho".into();
        }
        // «mitad», solo izquierda o derecha: vacía o con otro valor, el complemento se queda quieto (no busca visor ni acepta datos).
        if mitad == "izquierda" || mitad == "derecha" {
            self.mitad = mitad;
        } else {
            eprintln!("arbol: la clave mitad tiene que ser izquierda o derecha; el complemento se queda quieto");
            self.aviso = "⚠ mitad no válida".into();
        }
        self.etiqueta = c.get("etiqueta").map(|e| limpio(e)).unwrap_or_default();
        self.fondo = color(&c, "fondo", 16);
        self.activa = color(&c, "activa", 22);
        self.texto_activa = color(&c, "texto_activa", 255);
        self.gris_a = color(&c, "gris_a", 238);
        self.gris_b = color(&c, "gris_b", 240);
        self.texto = color(&c, "texto", 250);
        self.texto_etiqueta = color(&c, "texto_etiqueta", 250);
        self.texto_plegada = color(&c, "texto_plegada", 245);
        self.texto_aviso = color(&c, "texto_aviso", 242);
        self.yo = Some(get_plugin_ids().plugin_id);
        // Seleccionable hasta que se conteste a los permisos: si no, su pregunta («Allow? (y/n)») no puede recibir el foco ni la «y»
        // (auditoría de la v1.6). Deja de serlo al llegar la respuesta (PermissionRequestResult, en update).
        request_permission(&[
            PermissionType::ReadApplicationState,
            PermissionType::ChangeApplicationState,
            PermissionType::RunCommands,
            PermissionType::ReadCliPipes,
            PermissionType::WriteToStdin,
        ]);
        subscribe(&[EventType::PaneUpdate, EventType::TabUpdate, EventType::Mouse, EventType::PermissionRequestResult, EventType::Timer]);
    }

    fn update(&mut self, evento: Event) -> bool {
        match evento {
            Event::PaneUpdate(m) => {
                if self.mitad.is_empty() {
                    return false;
                }
                // El visor de esta mitad: el panel que lanza «pant-mitad.py <mitad>» (por palabras; la ruta puede ir entre comillas).
                // Su is_focused es lo que dice si esta mitad tiene el foco.
                let mio = m
                    .panes
                    .values()
                    .flatten()
                    .find(|p| !p.is_plugin && p.terminal_command.as_deref().map_or(false, |c| es_visor(c, &self.mitad)));
                // v1.6.1 (auditoría, fallo 1): si los permisos ya estaban dados, zellij no manda PermissionRequestResult y el panel se
                // quedaba seleccionable (el primer clic solo le daba el foco). Un PaneUpdate solo llega con permisos: ya no hace falta.
                if !self.no_seleccionable {
                    set_selectable(false);
                    self.no_seleccionable = true;
                }
                let mut cambio = false;
                if let Some(p) = mio {
                    self.visor = Some(p.id);
                    cambio = self.enfocada != p.is_focused;
                    self.enfocada = p.is_focused;
                }
                cambio
            }
            Event::TabUpdate(t) => {
                if let Some(a) = t.iter().find(|t| t.active).or(t.first()) {
                    if self.pantalla_cols != 0 && a.viewport_columns != self.pantalla_cols {
                        self.pantalla_cambio = true; // otra ventana o sin cliente: el próximo ancho es la nueva referencia
                        self.por_guardar = None;
                    }
                    self.pantalla_cols = a.viewport_columns;
                }
                false
            }
            Event::PermissionRequestResult(_) => {
                set_selectable(false);
                self.no_seleccionable = true;
                true
            }
            Event::Timer(t) => {
                if t >= 1.0 {
                    // la espera del ancho: solo guarda cuando ha pasado la última (el ancho lleva 1,2 s quieto)
                    self.esperas = self.esperas.saturating_sub(1);
                    if self.esperas == 0 {
                        self.guarda_ancho();
                    }
                } else if let Some(v) = self.visor {
                    self.un_paso(v);
                }
                false
            }
            Event::Mouse(Mouse::LeftClick(fila, columna)) => {
                let fila = fila.max(0) as usize;
                if let Some((_, _, _, acc)) = self.zonas.iter().find(|(f, a, b, _)| *f == fila && columna >= *a && columna < *b).cloned() {
                    let lleva = matches!(acc, Accion::Grupo(_) | Accion::Area(_) | Accion::Pos(_));
                    match acc {
                        Accion::Grupo(i) => self.ir_grupo(i),
                        Accion::Area(a) => self.ir_area(&a),
                        Accion::Pos(p) => self.ir_pos(p),
                        Accion::Subir => self.desplaza(false, 5),
                        Accion::Bajar => self.desplaza(true, 5),
                    }
                    // v1.6.1 (auditoría, fallo 2): un clic en la fila o en el árbol de ESTA mitad te lleva a ella: el foco pasa a su
                    // conversación (su visor), también si estabas en la otra mitad. Desplazar la columna no mueve el foco.
                    if lleva {
                        if let Some(v) = self.visor {
                            focus_terminal_pane(v, false, false);
                        }
                    }
                    return true;
                }
                false
            }
            Event::Mouse(Mouse::ScrollUp(n)) if self.parte == Parte::Columna => {
                self.desplaza(false, n.max(1));
                true
            }
            Event::Mouse(Mouse::ScrollDown(n)) if self.parte == Parte::Columna => {
                self.desplaza(true, n.max(1));
                true
            }
            _ => false,
        }
    }

    fn pipe(&mut self, m: PipeMessage) -> bool {
        if let PipeSource::Cli(id) = &m.source {
            unblock_cli_pipe_input(id);
        }
        // Cada tubería, solo de su origen: los datos («grupos», «mitades», «vista»), de «zellij pipe» (pant-mitad.py); las teclas
        // («foco», «nav», «ancho», «grupo»), de los atajos de la configuración (MessagePlugin). De otros complementos, nada.
        let de_cli = matches!(m.source, PipeSource::Cli(_));
        let de_tecla = matches!(m.source, PipeSource::Keybind);
        let permitida = match m.name.as_str() {
            "grupos" | "mitades" | "vista" => de_cli,
            "foco" | "nav" | "ancho" | "grupo" => de_tecla,
            _ => false,
        };
        if !permitida || self.mitad.is_empty() {
            return false;
        }
        let carga = match m.payload {
            Some(c) => c,
            None => return false, // cada «zellij pipe» llega otra vez al cerrarse, sin carga: no borra nada
        };
        match m.name.as_str() {
            "grupos" => {
                let nuevos: Vec<(String, String, String)> = carga
                    .split(';')
                    .filter_map(|g| {
                        let t: Vec<&str> = g.split('|').collect();
                        if t.len() >= 2 && !limpio(t[0]).is_empty() {
                            Some((limpio(t[0]), limpio(t[1]), t.get(2).map(|p| limpio(p)).unwrap_or_default()))
                        } else {
                            None
                        }
                    })
                    .collect();
                if !nuevos.is_empty() && nuevos != self.grupos {
                    self.grupos = nuevos;
                    true
                } else {
                    false
                }
            }
            "mitades" => {
                let mut cambio = false;
                for par in carga.split(';') {
                    if let Some((k, v)) = par.split_once('=') {
                        let (k, v) = (limpio(k), limpio(v));
                        if self.donde.get(&k) != Some(&v) {
                            self.donde.insert(k, v);
                            cambio = true;
                        }
                    }
                }
                cambio
            }
            "vista" => {
                let mut l = carga.split('\n');
                if l.next().map(|x| x.trim()) != Some(self.mitad.as_str()) {
                    return false; // la de la otra mitad
                }
                let ses = limpio(l.next().unwrap_or(""));
                let actual = l.next().and_then(|x| x.trim().parse::<usize>().ok());
                let mut v = Vec::new();
                for f in l {
                    if v.len() >= PESTANAS_MAX {
                        break;
                    }
                    let t: Vec<&str> = f.split('\t').collect();
                    if t.len() >= 3 {
                        // posiciones de 0 a POS_MAX; los textos, sin caracteres de control ni de formato
                        if let Some(pos) = t[0].trim().parse::<usize>().ok().filter(|p| *p <= POS_MAX) {
                            v.push(Pest {
                                pos,
                                area: sin_invisibles(t[1]),
                                rot: sin_invisibles(t[2]),
                                crudo: t.get(5).map(|x| sin_control(x)).unwrap_or_default(),
                                punto: t.get(3).map(|x| sin_invisibles(x)).unwrap_or_default(),
                                k: t.get(4).and_then(|x| x.trim().parse().ok()).unwrap_or(0),
                            });
                        }
                    }
                }
                let actual = actual.filter(|a| v.iter().any(|p| p.pos == *a)); // solo si está en la vista
                if ses != self.vista_ses {
                    self.recuerdo.retain(|(s, _), _| *s != ses);
                    self.manual = false;
                    self.desde = 0;
                    self.pendiente = 0; // las pulsaciones que quedaban eran para la otra sesión: no se mandan a esta
                }
                self.vista_ses = ses;
                self.vista = v;
                if self.pendiente == 0 {
                    self.actual = actual; // con pasos pendientes, la de pant-mitad.py es vieja: manda la que ya va a tener
                }
                if let Some(a) = actual {
                    if let Some(p) = self.vista.iter().find(|p| p.pos == a) {
                        self.recuerdo.insert((self.vista_ses.clone(), p.area.clone()), a);
                    }
                }
                true
            }
            "foco" => {
                // Ctrl+Opción ↑/↓: el foco pasa a la otra mitad. No se adivina aquí: lo dice el PaneUpdate siguiente (is_focused del visor).
                false
            }
            "nav" => {
                if self.parte == Parte::Columna && self.enfocada {
                    let q = carga.trim().to_string();
                    eprintln!("arbol {}: nav «{}» (actual {:?})", self.mitad, q, self.actual);
                    self.nav(&q);
                    return true;
                }
                false
            }
            "ancho" => {
                if self.parte == Parte::Columna && self.enfocada {
                    match carga.trim() {
                        "+" => self.cambia_ancho(true),
                        "-" => self.cambia_ancho(false),
                        _ => {}
                    }
                }
                false
            }
            "grupo" => {
                if self.parte != Parte::Fila || !self.enfocada || self.grupos.is_empty() {
                    return false;
                }
                let n = self.grupos.len();
                let yo = self.grupos.iter().position(|(_, s, _)| *s == self.mia());
                let destino = match carga.trim() {
                    "sig" => yo.map_or(Some(0), |y| vecino(y, n, true)),
                    "ant" => yo.map_or(n.checked_sub(1), |y| vecino(y, n, false)),
                    x => x.parse::<usize>().ok().filter(|k| *k >= 1 && *k <= n).and_then(|k| k.checked_sub(1)),
                };
                if let Some(d) = destino {
                    self.ir_grupo(d);
                    return true;
                }
                false
            }
            _ => false,
        }
    }

    fn render(&mut self, filas: usize, columnas: usize) {
        self.zonas.clear();
        match self.parte {
            Parte::Fila => self.pinta_fila(filas, columnas),
            Parte::Columna => {
                self.mira_ancho(columnas);
                self.pinta_columna(filas, columnas)
            }
        }
    }
}
