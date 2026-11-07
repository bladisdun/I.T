# Roadmap: planificación y levantamiento de redes (de 0 a 100)

## Perfil de partida

| Aspecto | Situación |
|---|---|
| Nivel actual | Básico (sabes qué es una IP, has configurado un router doméstico o Wi-Fi) |
| Rol actual | Soporte técnico / TI en la institución donde está la red real |
| Ecosistema | **Cisco** (en tu laboratorio y en la red real) |
| Dedicación | 6–10 h/semana (el plan asume **8 h/semana**) |
| Plazo | Sin prisa (12 meses o más): se prioriza la **profundidad** sobre la velocidad |
| Estilo de aprendizaje | Videos, libros y práctica primero |
| Objetivo | Asumir la red de tu institución, certificarte y poder ejercer en otra empresa |

**Duración estimada:** unas **56 semanas (13 meses)** hasta un nivel profesional sólido y certificado (CCNA), con semanas de consolidación incluidas. Después sigue una fase abierta hacia CCNP.

---

## Principios del plan

1. **Vas por la ruta Cisco de principio a fin.** Tu laboratorio y tu red real usan Cisco, así que todo lo que aprendas lo aplicas de inmediato. Pasas directo al CCNA, sin Network+, y el siguiente paso natural es CCNP Enterprise.
2. **Profundidad antes que velocidad.** Como no tienes prisa, cada fase tiene **semanas de consolidación** en las que no entra tema nuevo: repasas, repites laboratorios desde cero y cierras vacíos. No presentas el examen hasta dominar el temario, aunque ya podrías aprobarlo.
3. **Ciclo de estudio "práctica primero":**
   1. **Intenta:** abre el laboratorio y explora el tema aunque todavía no lo entiendas (15–20 min).
   2. **Mira:** el video del tema (Jeremy's IT Lab y otros).
   3. **Profundiza:** el capítulo del libro (Cisco Press) para el "por qué".
   4. **Reconstruye:** repite el laboratorio desde cero, sin guía.
   5. **Fija:** pasa lo aprendido a tarjetas de Anki.
4. **Tu trabajo es parte del plan.** Como ya estás en soporte TI, cada fase incluye tareas para ir asumiendo responsabilidades reales en la red, siempre con autorización.
5. **Que cada fase termine con un entregable** (diagrama, configuración o documento). Esos entregables forman tu portafolio en este repositorio.
6. **Lleva un diario de errores:** cada semana anota qué falló en tus laboratorios y por qué.

### Semana tipo (8 h)

| Día | Actividad | Tiempo |
|---|---|---|
| Lun | Explorar el laboratorio y ver el video del tema | 1,5 h |
| Mar | Libro (capítulo correspondiente) y tarjetas Anki | 1,5 h |
| Mié | Ejercicios: subnetting, preguntas tipo examen o leer `show` de equipos reales | 1 h |
| Jue | Reconstruir el laboratorio desde cero, sin guía | 1,5 h |
| Sáb | Laboratorio integrador o tarea aplicada en la red real | 2 h |
| Diario | Anki y 1 ejercicio de subnetting | 10 min |

---

## Fase 0: Preparación (semanas 1–2)

**Objetivo:** dejar listo el entorno de estudio y el laboratorio.

- [ ] Crear una cuenta en **Cisco Networking Academy** (gratuita) e instalar **Cisco Packet Tracer**.
- [ ] Instalar **Wireshark**, **Anki**, **draw.io** (diagrams.net), **PuTTY/SecureCRT** y un editor de notas (Obsidian o Notion).
- [ ] Hacer inventario de tu equipo Cisco (modelo, versión de IOS, puertos, licencias) y conseguir un **cable de consola** (USB a RJ45).
- [ ] Completar el laboratorio físico mínimo si te falta algo, comprando de segunda mano:
  - 2 switches Catalyst capa 2 (2960, 2960-X o similares)
  - 1 switch capa 3 (3560, 3650 o 3750), muy útil para inter-VLAN routing y HSRP
  - 2 routers ISR (1941, 2901 o 4321)
  - 1 access point Cisco (o cualquiera que admita VLANs y varios SSID)
  - 1 mini-PC o equipo viejo para pfSense/OPNsense y Linux
- [ ] Aprender a **recuperar contraseñas** y a hacer **reset de fábrica** en tus equipos (tarde o temprano lo necesitarás).
- [ ] Hablar con tu jefe o responsable de TI: contarle tu plan, pedir **autorización por escrito** para observar y documentar la red, y acordar qué puedes tocar y qué no. Pide también acceso **de solo lectura** (privilegio 1–5 o una cuenta AAA restringida) a los equipos de producción.

**Entregable:** el laboratorio funcionando, conexión por consola a cada equipo e inventario documentado.

---

## Fase 1: Fundamentos sólidos (semanas 3–12)

**Objetivo:** entender cómo viaja un paquete de extremo a extremo y saber construir el medio físico.

### Teoría
- Modelos **OSI y TCP/IP**: qué ocurre en cada capa y por qué existen.
- **Ethernet**: tramas, direcciones MAC, dúplex, autonegociación, dominios de colisión y de broadcast.
- **Medios físicos**: UTP (Cat5e, Cat6 y Cat6A), fibra monomodo y multimodo, conectores (LC, SC), transceptores SFP.
- **IPv4**: CIDR y direcciones privadas y públicas.
- **Subnetting y VLSM**: la habilidad más importante de toda la fase.
- **IPv6**: formato, tipos de dirección, SLAAC y EUI-64.
- **Protocolos base**: ARP, ICMP, DHCP, DNS, TCP (handshake, ventanas) y UDP.
- Dispositivos: switch, router, firewall, AP y controlador inalámbrico.

### Práctica
- Ponchar cables (T568A/T568B) y comprobarlos con un tester.
- Capturar con Wireshark un DHCP DORA, una resolución DNS, un ARP y un handshake TCP.
- Comandos de host: `ipconfig`/`ip a`, `ping`, `tracert`/`traceroute`, `nslookup`/`dig`, `arp -a`, `netstat`/`ss`.
- **Cisco IOS** desde el primer día: modos, `show running-config`, `show interfaces`, `show ip interface brief`, `show mac address-table`, `show cdp neighbors`, hostname, contraseñas, SSH, guardar y respaldar configuraciones.

### En tu trabajo
- Levantar un **diagrama lógico y físico** de la red: rangos IP, gateway, DNS, DHCP, racks y switches. Usa `show cdp neighbors detail` (solo lectura) para descubrir la topología.
- Rastrear un equipo de usuario hasta su puerto de switch (dirección MAC, luego `show mac address-table`, luego el puerto).
- Cuando resuelvas un ticket de conectividad, aplica el modelo OSI de forma consciente.

### Recursos
- **Videos:** Jeremy's IT Lab, *Free CCNA* (YouTube, días 1–15 aprox.).
- **Libro:** *CCNA 200-301 Official Cert Guide, Vol. 1* (Wendell Odom), partes I–III.
- **Curso:** Cisco NetAcad, *CCNA: Introduction to Networks (ITN)*.
- **Subnetting:** subnettingpractice.com y subnetipv4.com.

### Consolidación (semanas 11–12)
Repasa todo, haz el *Day 1–15 Review* de Jeremy y vuelve a hacer de memoria los laboratorios que más te costaron.

**Hito de salida:**
- Haces un subnetting /xx en menos de 1 minuto sin calculadora.
- Explicas paso a paso qué pasa cuando escribes una URL en el navegador.
- Tienes el diagrama de la red real.

---

## Fase 2: CCNA 200-301 (semanas 13–34)

**Objetivo:** dominar switching, routing, servicios, seguridad y automatización a nivel de certificación, y presentar el examen.

| Semanas | Bloque | Temas clave | Laboratorio | En tu trabajo (solo lectura u observación) |
|---|---|---|---|---|
| 13–16 | Switching | VLANs, trunks 802.1Q, DTP, VTP, CDP/LLDP, inter-VLAN routing (router-on-a-stick y SVI) | 3 VLANs (administrativos, docentes, estudiantes) | Documentar VLANs y trunks (`show vlan brief`, `show interfaces trunk`) |
| 17–18 | Redundancia L2 | STP, RSTP, PortFast, BPDU Guard, EtherChannel (LACP) | Topología triangular de switches; forzar el root bridge | Identificar el root bridge real y los EtherChannels |
| 19–22 | Routing | Tabla de enrutamiento, rutas estáticas y flotantes, **OSPFv2 de un área**, HSRP | 2 routers y un switch L3 con OSPF y HSRP | Leer `show ip route` e identificar el gateway y el routing real |
| 23–24 | Servicios IP | NAT/PAT, DHCP (y relay), NTP, DNS, SNMP, Syslog, QoS, SSH, TFTP/FTP | NAT hacia "Internet" simulado; DHCP con relay | Ubicar el servidor DHCP, el NAT y la fuente NTP |
| 25–26 | Seguridad | ACL estándar y extendidas, port security, DHCP snooping, DAI, AAA, conceptos de VPN y de 802.1X | Aislar estudiantes de la red administrativa con ACL | Revisar qué controles de seguridad existen y cuáles faltan |
| 27 | Inalámbricas | 802.11, canales, WLC vs. AP autónomo, WPA2/WPA3, SSID por VLAN | AP con 2 SSID mapeados a 2 VLANs | Mapear los SSID y las VLANs de la red Wi-Fi |
| 28 | Automatización | SDN, Catalyst Center (DNA Center), REST API, JSON/YAML, Ansible y Terraform (conceptos) | Llamar a la API del **Cisco DevNet Sandbox** con Postman | — |
| 29–31 | Consolidación | Reconstruir la topología integradora completa desde cero; troubleshooting de fallas inyectadas | Pide a alguien (o usa los labs de Jeremy) que te "rompa" la red y encuentra la falla | — |
| 32–34 | Simulacros y examen | Boson ExSim-Max y repaso de puntos débiles | — | — |

### Recursos
- **Videos:** Jeremy's IT Lab (curso completo, gratis, con laboratorios de Packet Tracer y tarjetas Anki).
- **Libros:** *CCNA 200-301 Official Cert Guide*, Vol. 1 y 2 (Wendell Odom), tu referencia de profundidad.
- **Práctica:** tus equipos físicos, Packet Tracer y, si quieres, **Cisco Modeling Labs (CML) Free** para topologías más grandes.
- **Simulacros:** **Boson ExSim-Max**. Reserva el examen cuando saques más del 85–90 % de forma constante.
- **Curso:** NetAcad, *SRWE* y *ENSA* (complementos opcionales).

> Antes de reservar, verifica en el sitio de Cisco la versión vigente del examen y su precio, porque los temarios se actualizan.

**Hito de salida:** **CCNA aprobado** y una topología integradora (VLANs, OSPF, HSRP, NAT, DHCP, ACL y Wi-Fi) documentada y respaldada en este repositorio.

**En tu trabajo:** con el CCNA, pide que te asignen **cambios menores supervisados** (asignar VLAN a un puerto, documentar o crear un SSID) siguiendo las reglas de oro de este documento.

---

## Fase 3: Planificación y diseño de redes (semanas 35–44)

**Objetivo:** pasar de configurar equipos a **diseñar una red completa** para cualquier entorno. Esta fase es la que te diferencia de un técnico que solo configura.

### 3.1 Metodología de proyecto
- **Levantamiento de requerimientos**: usuarios, aplicaciones, crecimiento a 3–5 años, presupuesto, restricciones del edificio y criticidad.
- Ciclo de vida **PPDIOO / PBM** de Cisco (planear, diseñar, implementar, operar, optimizar).
- Visita técnica (*site survey*): planos, distancias, canalizaciones, energía, climatización y ubicación de racks.

### 3.2 Cableado estructurado
- Normas: **ANSI/TIA-568** (cableado), **TIA-569** (canalizaciones y espacios), **TIA-606** (etiquetado y administración), **TIA-607** (puesta a tierra) e **ISO/IEC 11801**.
- Subsistemas: acometida, cuarto de equipos, backbone, horizontal y área de trabajo. Límite de 90 m + 10 m.
- Organización de racks, patch panels, gestión de cables y certificación (Fluke) frente a verificación.
- Esquema de etiquetado coherente y en el que se puedan hacer búsquedas.

### 3.3 Diseño lógico (enfoque Cisco)
- Modelo jerárquico: **núcleo, distribución y acceso**, y *collapsed core* para sitios medianos (lo más probable en un colegio).
- **Plan de direccionamiento IP** (resumible y escalable) y **plan de VLANs** por función: administración, docentes, estudiantes, invitados, VoIP, cámaras, IoT e impresoras.
- Redundancia: enlaces dobles, EtherChannel, HSRP, **StackWise** y doble ISP con failover.
- Dimensionamiento: ancho de banda por usuario, sobresuscripción de uplinks, **presupuesto de PoE** (`show power inline`) y UPS (autonomía).
- Selección de equipos: familias Catalyst 9000, Meraki y Catalyst Wireless; ciclo de vida de los equipos (fechas de **End-of-Life / End-of-Support** de Cisco).

### 3.4 Diseño Wi-Fi
- Diseño por **cobertura frente a capacidad** (un salón con 40 estudiantes no es lo mismo que un pasillo).
- Plan de canales en 2,4 GHz, 5 GHz y 6 GHz, potencia, roaming y densidad de AP.
- Herramientas: Ekahau (pago) o alternativas como NetSpot, WiFi Analyzer y mapas de calor manuales.

### 3.5 Documentación y presupuesto
- Diagramas físicos y lógicos (draw.io con la librería de iconos Cisco), **IPAM** (NetBox o phpIPAM) e inventario.
- **BOM** (lista de materiales), cotizaciones, cronograma de implementación y plan de rollback.

### Recursos
- **Libro:** *Top-Down Network Design* (Priscilla Oppenheimer).
- **Videos:** charlas de Cisco Live sobre diseño de campus (gratis en ciscolive.com, sección *on-demand library*).
- Guías de diseño validadas de Cisco (**Cisco Validated Designs**, CVD) para campus.
- Resúmenes de las normas TIA (guías de fabricantes como Panduit o Siemon).

### Entregable estrella
**Propuesta de rediseño de la red de tu institución:** requerimientos, diagnóstico de la red actual (equipos en fin de vida, cuellos de botella, riesgos), diseño físico y lógico, plan IP/VLAN, diseño Wi-Fi, BOM con costos y plan de migración por fases. Preséntala a tu jefe: es tu mejor carta de presentación, dentro y fuera de la institución.

---

## Fase 4: Seguridad, operación y monitoreo (semanas 45–56)

**Objetivo:** que la red que diseñas sea segura, observable y mantenible.

- **Hardening de Cisco IOS**: SSH v2 únicamente, AAA, `login block-for`, desactivar servicios innecesarios, banners, control de acceso a las líneas VTY y gestión fuera de banda.
- **Firewall perimetral**: pfSense u OPNsense en el laboratorio (reglas, NAT, zonas, multi-WAN); conceptos de Cisco Firepower/Secure Firewall.
- **Segmentación** entre VLANs con políticas, red de invitados aislada y portal cautivo.
- **Filtrado de contenido** (importante en colegios): filtrado por DNS (Cisco Umbrella, OpenDNS o Pi-hole) y políticas por grupo.
- **VPN**: IPsec site-to-site en routers ISR y acceso remoto (AnyConnect/Secure Client, WireGuard).
- **802.1X con RADIUS**: Cisco ISE (conceptos), FreeRADIUS o NPS en el laboratorio; WPA2/WPA3-Enterprise.
- **Monitoreo**: Zabbix o LibreNMS con SNMP, alertas, gráficas de uso (Grafana) y syslog centralizado.
- **Respaldos de configuración** automáticos (Oxidized) y control de versiones con Git.
- **Ciclo de vida de IOS**: actualizar software de forma segura (verificar el hash MD5/SHA, revisar espacio en flash, preparar plan de rollback) y leer avisos de seguridad de Cisco (PSIRT).
- **Linux básico** para redes: shell, servicios, `systemd`, `nftables`, `tcpdump`.
- **Troubleshooting metódico**: de abajo hacia arriba, divide y vencerás, seguir el camino del paquete. Herramientas Cisco: `debug` con cuidado, SPAN y `show tech-support`.
- **Operación**: gestión de cambios, ventanas de mantenimiento, conceptos de ITIL, documentación de incidentes.

### Consolidación (semanas 55–56)
Monta la réplica completa, haz una auditoría a tu propia red de laboratorio y redacta su runbook (manual de operación).

**Hito de salida:** en tu laboratorio, una réplica de la red diseñada en la Fase 3, con hardening, firewall, VLANs segmentadas, Wi-Fi Enterprise, VPN, monitoreo con alertas y respaldos automáticos, más su runbook.

**En tu trabajo:** propone (y, si te autorizan, implementa) un monitoreo SNMP y respaldos automáticos de la red real. Son mejoras de bajo riesgo y alto valor.

---

## Fase 5: Especialización y empleabilidad (semana 57 en adelante)

### Ruta principal recomendada: Cisco Enterprise
1. **CCNP Enterprise**: núcleo **ENCOR (350-401)**, y luego un examen de concentración. **ENARSI** (routing avanzado y VPN) es el más útil para operar redes; **ENWLSD** (diseño inalámbrico) encaja si tu fuerte será el Wi-Fi del campus.
2. Al aprobar ENCOR obtienes también **Cisco Certified Specialist – Enterprise Core**, que suma al CV aunque todavía no tengas el CCNP completo.

### Ramas complementarias (elige una)

| Ruta | Cuándo elegirla | Certificación sugerida |
|---|---|---|
| **Automatización** | Te gusta programar | Python (Netmiko, NAPALM), Ansible, **Cisco CCNA Automation** (antes DevNet Associate) |
| **Seguridad de red** | Te atraen los firewalls | Cisco CCNP Security, Fortinet FCP o Palo Alto PCNSA |
| **Wi-Fi** | Campus, colegios, hoteles | CWNA, y luego ENWLSD/ENWLSI de Cisco |
| **MikroTik** | Si vas a trabajar con ISPs o pymes en Latinoamérica | MTCNA |
| **Cloud** | Empresas que migran a la nube | AWS Advanced Networking o Azure AZ-700 (tras un nivel associate) |

### Empleabilidad
- **Portafolio** en GitHub (este repositorio): diagramas, configuraciones saneadas (sin contraseñas ni IP públicas reales), la propuesta de diseño y los laboratorios.
- CV orientado a logros: "Diseñé la segmentación de una red de N usuarios", "Implementé monitoreo y respaldos automáticos".
- Tu experiencia en soporte, sumada a la responsabilidad que asumas sobre la red real, te permite postular a cargos como **Network Administrator / Network Engineer I**.

---

## Adaptación a "cualquier entorno"

| Entorno | Rasgos clave de diseño |
|---|---|
| **Hogar / SOHO** | Router todo en uno, 1–2 VLANs, Wi-Fi mesh, seguridad básica |
| **Pyme / oficina** | Collapsed core, firewall dedicado, VLANs por área, VPN, respaldo de ISP (Meraki es muy común aquí) |
| **Colegio / campus** | Alta densidad Wi-Fi, filtrado de contenido, red de estudiantes aislada, 802.1X, varios edificios con fibra |
| **Empresa multisede** | Jerarquía de tres capas, OSPF, VPN site-to-site o SD-WAN (Catalyst SD-WAN), NOC y monitoreo |
| **Industrial / IoT** | Segmentación estricta OT/IT, equipos industriales (Cisco IE), alta disponibilidad, determinismo |
| **Data center** | Spine-leaf, alta densidad 10/25/100G, redundancia total, automatización (Nexus, ACI) |

---

## Línea de tiempo resumida

```
Sem  1–2   ██ Fase 0  Preparación
Sem  3–12  ██████████ Fase 1  Fundamentos (incluye consolidación)
Sem 13–34  ██████████████████████ Fase 2  CCNA  ➜ EXAMEN
Sem 35–44  ██████████ Fase 3  Planificación y diseño  ➜ PROPUESTA REAL
Sem 45–56  ████████████ Fase 4  Seguridad y operación   ➜ RED RÉPLICA + RUNBOOK
Sem 57+    ███... Fase 5  CCNP Enterprise y especialización
```

## Reglas de oro en la red real

1. Nunca hagas un cambio sin autorización, sin respaldo previo de la configuración (`copy running-config tftp:` o similar) y sin plan de rollback.
2. Prueba todo primero en el laboratorio.
3. Para cambios remotos riesgosos, usa `reload in 10` (o `configure replace` / archive) como red de seguridad, y cancélalo con `reload cancel` si todo salió bien.
4. Haz los cambios en ventanas de mantenimiento y avisa a los usuarios.
5. Documenta antes, durante y después.
6. No hagas escaneos ni capturas de tráfico de terceros sin permiso explícito.

---

## Seguimiento de progreso

- [ ] Fase 0: laboratorio operativo, inventario y permisos acordados
- [ ] Fase 1: subnetting en menos de 1 minuto y diagrama de la red real
- [ ] Fase 2: CCNA aprobado y primeros cambios supervisados en la red real
- [ ] Fase 3: propuesta de diseño presentada
- [ ] Fase 4: red réplica segura y monitoreada, más el runbook
- [ ] Fase 5: ENCOR aprobado y portafolio publicado
