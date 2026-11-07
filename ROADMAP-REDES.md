# Roadmap: planificación y levantamiento de redes (de 0 a 100)

## Perfil de partida

| Aspecto | Situación |
|---|---|
| Nivel actual | Básico (sabes qué es una IP, has configurado un router doméstico o Wi-Fi) |
| Dedicación | 6–10 h/semana (el plan asume **8 h/semana**) |
| Objetivo | Trabajar en la red de una empresa o colegio, certificarte y poder ejercer en otra empresa |
| Recursos | Equipos físicos y acceso a una red real |

**Duración estimada:** unas 52 semanas (12 meses) hasta un nivel profesional sólido y certificado (CCNA), más una fase abierta de especialización.

---

## Principios del plan (cómo optimizar el tiempo)

1. **Ve directo al CCNA.** Con tu nivel no hace falta pasar por CompTIA Network+. Los fundamentos de la Fase 1 cubren lo mismo y te ahorran unos 3 meses y el costo de un examen.
2. **Reparte el tiempo 40 % teoría y 60 % práctica.** Todo lo que estudies lo configuras ese mismo día o esa misma semana.
3. **Usa repetición espaciada.** Pasa cada concepto a tarjetas de Anki y repásalas 10 minutos al día; esto es lo que consolida la teoría.
4. **Usa la red real como laboratorio de observación, no de experimentos.** En la red de producción documentas, mides y propones cambios. Los cambios los pruebas primero en tu laboratorio.
5. **Que cada fase termine con un entregable** (diagrama, configuración o documento). Esos entregables forman tu portafolio para conseguir trabajo.
6. **Repasa tus errores.** Cada semana anota qué falló en tus laboratorios y por qué, porque ahí es donde más se aprende.

### Semana tipo (8 h)

| Día | Actividad | Tiempo |
|---|---|---|
| Lun | Teoría (video o libro) y tarjetas Anki | 1,5 h |
| Mar | Laboratorio del tema (Packet Tracer o equipos físicos) | 1,5 h |
| Mié | Teoría y ejercicios (subnetting o preguntas tipo examen) | 1 h |
| Jue | Laboratorio | 1,5 h |
| Sáb | Laboratorio integrador o trabajo sobre la red real (documentar, medir) | 2 h |
| Diario | Anki y 1 ejercicio de subnetting | 10 min |

---

## Fase 0: Preparación (semanas 1–2)

**Objetivo:** dejar listo el entorno de estudio y el laboratorio.

- [ ] Crear una cuenta en **Cisco Networking Academy** (gratuita) e instalar **Cisco Packet Tracer**.
- [ ] Instalar **Wireshark**, **Anki**, **draw.io** (diagrams.net) y un editor de notas (Obsidian o Notion).
- [ ] Hacer inventario de tu equipo físico (modelo, IOS/firmware, puertos) y conseguir un **cable de consola** (USB a RJ45).
- [ ] Laboratorio físico mínimo recomendado, comprado de segunda mano:
  - 2 switches Cisco Catalyst capa 2 (2960, 2960-X o similares)
  - 1 switch capa 3 (3560 o 3650), opcional pero muy útil
  - 2 routers Cisco ISR (1941, 2901 o 4321)
  - 1 access point (cualquiera que admita VLANs y varios SSID)
  - 1 mini-PC o equipo viejo para pfSense/OPNsense y Linux
- [ ] Pedir **autorización por escrito** al responsable de la red real (colegio o empresa) para observarla y documentarla, y acordar qué puedes tocar y qué no.

**Entregable:** el laboratorio funcionando y conexión por consola a cada equipo.

---

## Fase 1: Fundamentos sólidos (semanas 3–10)

**Objetivo:** entender cómo viaja un paquete de extremo a extremo y saber construir el medio físico.

### Teoría
- Modelos **OSI y TCP/IP**: qué ocurre en cada capa y por qué existen.
- **Ethernet**: tramas, direcciones MAC, dúplex, autonegociación, dominios de colisión y de broadcast.
- **Medios físicos**: UTP (Cat5e, Cat6 y Cat6A), fibra monomodo y multimodo, conectores (LC, SC), transceptores SFP.
- **IPv4**: clases (como historia), CIDR, direcciones privadas y públicas.
- **Subnetting y VLSM**: la habilidad más importante de toda la fase.
- **IPv6**: formato, tipos de dirección, SLAAC y EUI-64.
- **Protocolos base**: ARP, ICMP, DHCP, DNS, TCP (handshake, ventanas) y UDP.
- Dispositivos: hub, switch, router, firewall, AP, controlador.

### Práctica
- Ponchar cables (T568A/T568B, directo y cruzado) y comprobarlos con un tester.
- Capturar con Wireshark un DHCP DORA, una resolución DNS, un ARP y un handshake TCP.
- Comandos de host: `ipconfig`/`ip a`, `ping`, `tracert`/`traceroute`, `nslookup`/`dig`, `arp -a`, `netstat`/`ss`.
- Primeros pasos en IOS: modos, `show running-config`, hostname, contraseñas, SSH básico.

### Red real
- Levantar un **diagrama lógico y físico** de la red del colegio o empresa: rangos IP, gateway, DNS, DHCP, ubicación de racks y switches.

### Recursos
- **Jeremy's IT Lab: CCNA** (YouTube, gratis, días 1–15 aprox.).
- Cisco NetAcad: *CCNA: Introduction to Networks (ITN)*.
- Práctica de subnetting: subnettingpractice.com y subnetipv4.com.

**Hito de salida:**
- Haces un subnetting /xx en menos de 1 minuto sin calculadora.
- Explicas paso a paso qué pasa cuando escribes una URL en el navegador.
- Tienes el diagrama de la red real.

---

## Fase 2: CCNA 200-301 (semanas 11–28)

**Objetivo:** dominar switching, routing, servicios, seguridad y automatización a nivel de certificación, y presentar el examen.

| Semanas | Bloque | Temas clave | Laboratorio físico |
|---|---|---|---|
| 11–14 | Switching | VLANs, trunks 802.1Q, VTP (concepto), DTP, CDP/LLDP, inter-VLAN routing (router-on-a-stick y SVI) | 3 VLANs (administrativos, docentes, estudiantes) con un router-on-a-stick |
| 15–16 | Redundancia L2 | STP, RSTP, PortFast, BPDU Guard, EtherChannel (LACP) | Topología triangular de switches; forzar el root bridge |
| 17–19 | Routing | Tabla de enrutamiento, rutas estáticas y flotantes, **OSPFv2 de un área**, FHRP (HSRP) | 2 routers y un switch L3 con OSPF y HSRP |
| 20–21 | Servicios IP | NAT/PAT, DHCP (y relay), NTP, DNS, SNMP, Syslog, QoS (conceptos), SSH, TFTP/FTP | NAT hacia "Internet" simulado; DHCP centralizado con relay |
| 22–23 | Seguridad | ACL estándar y extendidas, port security, DHCP snooping, DAI, AAA, conceptos de VPN y de 802.1X | Aislar estudiantes de la red administrativa con ACL |
| 24 | Inalámbricas | Estándares 802.11, canales, WLC vs. AP autónomo, WPA2/WPA3, SSID por VLAN | AP con 2 SSID mapeados a 2 VLANs |
| 25 | Automatización | SDN, controladores, REST API, JSON/YAML, Ansible y Puppet (conceptos) | Leer y modificar JSON; llamar a una API pública con Postman |
| 26–28 | Repaso y examen | Simulacros, laboratorios de troubleshooting, puntos débiles | Recrear desde cero toda la topología integradora |

### Recursos
- **Jeremy's IT Lab** (curso completo, gratis, con laboratorios de Packet Tracer).
- Libro: *CCNA 200-301 Official Cert Guide* (Wendell Odom), volúmenes 1 y 2.
- Simulacros: **Boson ExSim-Max**. Reserva el examen cuando saques más del 85 % de forma constante.
- NetAcad: *Switching, Routing and Wireless Essentials (SRWE)* y *Enterprise Networking, Security and Automation (ENSA)*.

> Antes de reservar, verifica en el sitio de Cisco la versión vigente del examen y su precio, porque los temarios se actualizan.

**Hito de salida:** **CCNA aprobado** y una topología integradora (VLANs, OSPF, HSRP, NAT, DHCP, ACL y Wi-Fi) documentada y respaldada.

---

## Fase 3: Planificación y diseño de redes (semanas 29–38)

**Objetivo:** pasar de configurar equipos a **diseñar una red completa** para cualquier entorno. Esta fase es la que te diferencia de un técnico que solo configura.

### 3.1 Metodología de proyecto
- **Levantamiento de requerimientos**: usuarios, aplicaciones, crecimiento a 3–5 años, presupuesto, restricciones del edificio y criticidad.
- Ciclo **PPDIOO / PBM** (planear, diseñar, implementar, operar, optimizar).
- Visita técnica (*site survey*): planos, distancias, rutas de canalización, energía, climatización y ubicación de racks.

### 3.2 Cableado estructurado
- Normas: **ANSI/TIA-568** (cableado), **TIA-569** (canalizaciones y espacios), **TIA-606** (etiquetado y administración), **TIA-607** (puesta a tierra) e **ISO/IEC 11801**.
- Subsistemas: acometida, cuarto de equipos, backbone, horizontal y área de trabajo. Límite de 90 m + 10 m.
- Organización de racks, patch panels, gestión de cables y certificación (Fluke) frente a verificación.
- Esquema de etiquetado coherente y en el que se puedan hacer búsquedas.

### 3.3 Diseño lógico
- Modelo jerárquico: **núcleo, distribución y acceso**, y *collapsed core* para sitios medianos.
- **Plan de direccionamiento IP** (resumible y escalable) y **plan de VLANs** por función: administración, docentes, estudiantes, invitados, VoIP, cámaras, IoT e impresoras.
- Redundancia: enlaces dobles, EtherChannel, FHRP y doble ISP con failover.
- Dimensionamiento: ancho de banda por usuario, sobresuscripción (*oversubscription*) de uplinks, **presupuesto de PoE** y UPS (autonomía).

### 3.4 Diseño Wi-Fi
- Diseño por **cobertura frente a capacidad** (un salón con 40 estudiantes no es lo mismo que un pasillo).
- Plan de canales en 2,4 GHz, 5 GHz y 6 GHz, potencia, roaming y densidad de AP.
- Herramientas: Ekahau (pago) o alternativas como NetSpot, WiFi Analyzer y mapas de calor manuales.

### 3.5 Documentación y presupuesto
- Diagramas físicos y lógicos (draw.io), **IPAM** (NetBox o phpIPAM) e inventario.
- **BOM** (lista de materiales), cotizaciones, cronograma de implementación y plan de rollback.

### Entregable estrella
**Propuesta de rediseño de la red del colegio o empresa real:** requerimientos, diagnóstico de la red actual, diseño físico y lógico, plan IP/VLAN, diseño Wi-Fi, BOM con costos y plan de migración por fases. Este documento es tu mejor carta de presentación.

**Recursos:** *Top-Down Network Design* (Priscilla Oppenheimer), resúmenes de las normas TIA (guías de fabricantes como Panduit o Siemon) y la documentación de NetBox.

---

## Fase 4: Seguridad, operación y monitoreo (semanas 39–48)

**Objetivo:** que la red que diseñas sea segura, observable y mantenible.

- **Firewall perimetral**: pfSense u OPNsense (reglas, NAT, alias, zonas, failover multi-WAN).
- **Segmentación** entre VLANs con políticas, red de invitados aislada y portal cautivo.
- **Filtrado de contenido** (importante en colegios): DNS filtering (Pi-hole, OpenDNS/Cisco Umbrella) y políticas por grupo.
- **VPN**: WireGuard y OpenVPN para acceso remoto e IPsec site-to-site.
- **802.1X con RADIUS** (FreeRADIUS o NPS) y WPA2/WPA3-Enterprise.
- **Monitoreo**: Zabbix o LibreNMS con SNMP, alertas, gráficas de uso (Grafana) y syslog centralizado.
- **Respaldos de configuración** automáticos (Oxidized o RANCID) y control de versiones con Git.
- **Linux básico** para redes: shell, servicios, `systemd`, `iptables`/`nftables`, `tcpdump`.
- **Troubleshooting metódico**: de abajo hacia arriba, divide y vencerás, seguir el camino del paquete.
- **Operación**: gestión de cambios, ventanas de mantenimiento, conceptos de ITIL, documentación de incidentes.

**Hito de salida:** en tu laboratorio, una réplica de la red diseñada en la Fase 3, con firewall, VLANs segmentadas, Wi-Fi Enterprise, VPN, monitoreo con alertas y respaldos automáticos.

---

## Fase 5: Especialización y empleabilidad (semana 49 en adelante)

Elige una o dos ramas según tu entorno laboral:

| Ruta | Cuándo elegirla | Certificación sugerida |
|---|---|---|
| **MikroTik** | Muy usado en ISPs, pymes y colegios en Latinoamérica | MTCNA, luego MTCRE |
| **Enterprise Cisco** | Empresas medianas y grandes | CCNP Enterprise (ENCOR + ENARSI) |
| **Seguridad de red** | Te atraen los firewalls y la ciberseguridad | Fortinet FCP/NSE 4, Palo Alto PCNSA |
| **Wi-Fi** | Campus, colegios, hoteles | CWNA |
| **Automatización** | Te gusta programar | Python (Netmiko, NAPALM), Ansible, Cisco DevNet Associate |
| **Cloud** | Empresas que migran a la nube | AWS Advanced Networking o Azure AZ-700 (tras un nivel associate) |

### Empleabilidad
- **Portafolio** en GitHub (este repositorio): diagramas, configuraciones saneadas, la propuesta de diseño y los laboratorios.
- CV orientado a logros: "Diseñé la segmentación de una red de N usuarios", "Reduje incidencias de Wi-Fi en X %".
- LinkedIn con certificaciones y publicaciones sobre tus proyectos.

---

## Adaptación a "cualquier entorno"

| Entorno | Rasgos clave de diseño |
|---|---|
| **Hogar / SOHO** | Router todo en uno, 1–2 VLANs, Wi-Fi mesh, seguridad básica |
| **Pyme / oficina** | Collapsed core, firewall dedicado, VLANs por área, VPN, respaldo de ISP |
| **Colegio / campus** | Alta densidad Wi-Fi, filtrado de contenido, red de estudiantes aislada, 802.1X, varios edificios con fibra |
| **Empresa multisede** | Jerarquía de tres capas, OSPF, VPN site-to-site o SD-WAN, NOC y monitoreo |
| **Industrial / IoT** | Segmentación estricta OT/IT, equipos industriales, alta disponibilidad, determinismo |
| **Data center** | Spine-leaf, alta densidad 10/25/100G, redundancia total, automatización |

---

## Línea de tiempo resumida

```
Sem  1–2   ██ Fase 0  Preparación
Sem  3–10  ████████ Fase 1  Fundamentos
Sem 11–28  ██████████████████ Fase 2  CCNA  ➜ EXAMEN
Sem 29–38  ██████████ Fase 3  Planificación y diseño  ➜ PROPUESTA REAL
Sem 39–48  ██████████ Fase 4  Seguridad y operación   ➜ RED RÉPLICA
Sem 49+    ███... Fase 5  Especialización y empleo
```

## Reglas de oro en la red real

1. Nunca hagas un cambio sin autorización, sin respaldo previo de la configuración y sin plan de rollback.
2. Prueba todo primero en el laboratorio.
3. Haz los cambios en ventanas de mantenimiento y avisa a los usuarios.
4. Documenta antes, durante y después.
5. No hagas escaneos ni capturas de tráfico de terceros sin permiso explícito.

---

## Seguimiento de progreso

- [ ] Fase 0: laboratorio operativo
- [ ] Fase 1: subnetting en menos de 1 minuto y diagrama de la red real
- [ ] Fase 2: CCNA aprobado
- [ ] Fase 3: propuesta de diseño entregada
- [ ] Fase 4: red réplica segura y monitoreada
- [ ] Fase 5: primera certificación de especialización y portafolio publicado
