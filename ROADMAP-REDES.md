# Roadmap: planificación y levantamiento de redes (de 0 a 100)

> Basado en el [diagnóstico inicial](DIAGNOSTICO-INICIAL.md) y en el resumen de 12 sesiones de trabajo en la red del colegio.

## Perfil de partida

| Aspecto | Situación |
|---|---|
| Quién eres | **Desarrollador de software** a cargo de TI de un colegio y prácticamente solo en el área. Principiante en redes |
| Nivel en redes | Básico: conceptos sueltos correctos, sin bases teóricas (subnetting, capa 2 frente a 3, NAT, STP) y poca práctica en la CLI de Cisco |
| Fortalezas | Programación, Git, despliegue en VPS con Dokploy, planeación por fases y pilotos, evaluar herramientas por costo y reversibilidad, redactar solicitudes para directivas |
| Red real | Plana (un solo /24 en VLAN 1, ~58 dispositivos); switches Cisco 2960X, 2960CX y SG200; 7 FortiAP con FortiEdge Cloud; router del operador bloqueado; Starlink de respaldo |
| Bloqueos actuales | Contraseña del switch núcleo en manos de otro administrador; una contraseña expuesta pendiente de rotar |
| Proyectos activos | Gestión centralizada de equipos (Sysprep, Clonezilla, Ansible, Semaphore y NetBird; piloto en la sala Maker), segmentación con VLANs y diagnóstico del Wi-Fi |
| Restricción | **Política de software libre y gratuito**, sin presupuesto para licencias |
| Dedicación | 6–10 h/semana (el plan asume **8 h/semana**) |
| Estilo | Videos, libros y práctica primero; aprendes resolviendo problemas reales |
| Objetivo | Dominar la red del colegio, certificarte y poder ejercer en cualquier entorno |

**Duración estimada:** unas **61 semanas (14 meses)**. Después sigue una fase abierta de especialización.

---

## Principios del plan

1. **Cada tema se aplica en una tarea real del colegio.** Al final de este documento hay una tabla que une tareas, temas y fases.
2. **Primero, no romper nada.** En producción, solo comandos `show` hasta la semana 13. Cualquier cambio se ensaya antes en una **réplica de la red del colegio en Packet Tracer**.
3. **Ritmo desigual a propósito.** La automatización (Ansible, Git, YAML, scripts) avanzará rápido por tu perfil de desarrollador. A redes y Wi-Fi les doy más tiempo y práctica.
4. **Todo el material obligatorio es gratuito.** Lo que es de pago aparece marcado como *opcional*: libros, simulacros y exámenes de certificación.
5. **Profundidad antes que velocidad:** cada fase tiene semanas de consolidación.
6. **Ciclo de estudio:** intentar en el laboratorio, ver el video, leer la documentación o el libro, reconstruir sin guía y pasar lo aprendido a Anki.
7. **Una sola fuente de verdad.** Hoy la misma pregunta termina repartida en varias sesiones con agentes. Centraliza la documentación del colegio (inventario, diagramas, decisiones, runbooks) en **un repositorio privado**, sin contraseñas ni secretos. Abre cada sesión de trabajo con ese contexto y retoma la sesión del tema en vez de abrir una nueva.

### Semana tipo (8 h)

| Día | Actividad | Tiempo |
|---|---|---|
| Lun | Redes: explorar el laboratorio y ver el video | 1,5 h |
| Mar | Redes: documentación o libro y tarjetas Anki | 1,5 h |
| Mié | Sistemas y automatización (proyecto real: Ansible, imágenes, Linux) | 1,5 h |
| Jue | Redes: reconstruir el laboratorio sin guía | 1,5 h |
| Sáb | **Tarea real del colegio** relacionada con el tema de la semana | 2 h |
| Diario | Anki y 1 ejercicio de subnetting | 10 min |

---

## Fase 0: Credenciales, respaldos y réplica (semanas 1–3)

**Objetivo:** que la red no dependa de una sola persona ni de contraseñas expuestas, y tener dónde practicar sin riesgo.

### Gobierno de credenciales (prioridad 1)
- [ ] **Rotar la contraseña que quedó expuesta** en el chat.
- [ ] Montar una **bóveda de contraseñas**: Bitwarden (plan gratuito) o **Vaultwarden** autoalojado. Si lo alojas en tu VPS, evalúa el riesgo de tener credenciales internas en un servidor expuesto a Internet: activa 2FA, respaldos cifrados y acceso solo por VPN.
- [ ] **Recuperar el acceso al switch núcleo:**
  1. Por la vía institucional: solicitud formal para que el otro administrador entregue la contraseña o la cambie contigo presente.
  2. Si no es posible: **procedimiento de recuperación de contraseña del 2960X** por consola. Requiere reiniciar el núcleo, lo que deja a todo el colegio sin red unos minutos. Hazlo con ventana de mantenimiento y autorización escrita, y **ensáyalo antes** en un switch de laboratorio o en Packet Tracer.
- [ ] Documentar quién tiene acceso a qué (switches, FortiEdge Cloud, portal del operador, Starlink, VPS) y dejar un **sobre de contingencia** para directivas, para que el colegio no dependa solo de ti.

### Respaldos e inventario
- [ ] En cada switch al que tengas acceso, ejecuta `terminal length 0` y luego `show running-config`, y guarda la salida en un archivo con fecha. **Las configuraciones van a una carpeta privada, nunca a Git** si contienen claves o comunidades SNMP.
- [ ] Completar el inventario existente con número de serie, versión de IOS y fecha de fin de soporte.

### Laboratorio
- [ ] Cuenta en **Cisco NetAcad** (gratis), **Packet Tracer**, Wireshark, Anki y draw.io.
- [ ] **Réplica de la red actual en Packet Tracer:** los 2960X y 2960CX, la red plana y el gateway como router genérico. Será tu banco de pruebas durante todo el roadmap.
- [ ] VirtualBox con una VM Ubuntu Server (para Ansible, Semaphore y herramientas de monitoreo).

**Hito:** credencial rotada, bóveda funcionando, plan de acceso al núcleo aprobado, respaldos hechos y réplica en Packet Tracer.

---

## Fase 1: Fundamentos aplicados a tu red (semanas 4–15)

### Pista Redes

| Semanas | Tema | Aplicación en el colegio |
|---|---|---|
| 4–5 | OSI y TCP/IP; **capa 2 frente a capa 3** | Explicar por qué tus switches no pueden dar salida a Internet a una VLAN nueva sin un dispositivo de capa 3 |
| 6 | Ethernet, MAC, ARP, **velocidad y dúplex** | Investigar los equipos que negocian a 10/100: `show interfaces status`, revisar cables y switches de escritorio |
| 7 | Cableado y medios | Revisar y probar los puntos de red con problemas de velocidad |
| 8–10 | **Subnetting y VLSM desde cero** | Diseñar en papel el plan de direcciones para segmentar el /24 actual |
| 11 | **DHCP** a fondo, DNS, **NAT y doble NAT** | Analizar el TP-Link (posible segundo DHCP o doble NAT) con tu `diagnostico_dhcp.ps1` y Wireshark; explicar qué pasa si se agota el rango |
| 12 | **Wi-Fi básico:** 2,4 y 5 GHz, canales, potencia, roaming, solapamiento | **Recorrido de medición** por zonas con `medir_punto.ps1` y un analizador gratuito (WiFi Analyzer o inSSIDer gratuito); primer mapa de cobertura |
| 13 | **Cisco IOS práctico:** `show`, configuración básica, guardar, respaldar, `reload in` | Primer cambio real de bajo riesgo, con respaldo: **activar LLDP** (`lldp run`) |
| 14–15 | **Consolidación** | Repetir el diagnóstico y rehacer laboratorios |

### Pista Sistemas: proyecto de gestión de equipos (en curso)
Este proyecto ya está en marcha, así que lo estudias mientras lo ejecutas:
- **Imagen de Windows:** UEFI y Secure Boot, BitLocker, VMD/RST (controladores de disco), Sysprep con `unattend.xml` y Clonezilla Live por USB. **Piloto: 1 portátil Asus.**
- **Ansible para Windows:** WinRM u OpenSSH, inventarios, módulos `ansible.windows` y `community.windows`, idempotencia. Primer playbook en el Asus piloto dentro del repositorio `cajhh-ansible`.
- **Linux operativo** (rápido para ti): SSH con llaves, systemd, logs y redes en Linux (`ip a`, `ip route`, `ss`).
- **Semaphore** (interfaz web de Ansible) en Docker, aprovechando tu experiencia con contenedores.

### Recursos (gratuitos)
- Jeremy's IT Lab, *Free CCNA* (días 1–15) y NetAcad *Introduction to Networks*.
- subnettingpractice.com.
- Documentación oficial de Ansible: *Windows Guides*.
- *Opcional (de pago):* *CCNA 200-301 Official Cert Guide, Vol. 1* (Wendell Odom).

**Hito de salida:**
- Repites el diagnóstico con las preguntas 1, 4, 7, 8, 9 y 14 correctas.
- Explicas en una página por qué la red plana es un problema.
- Tienes un mapa de cobertura Wi-Fi por zonas.
- LLDP está activo.
- El primer playbook corre en el Asus piloto.

---

## Fase 2: Nivel CCNA aplicado a la segmentación (semanas 16–39)

| Semanas | Bloque | Laboratorio (réplica) | Tarea real |
|---|---|---|---|
| 16–19 | VLANs, **troncales 802.1Q, native VLAN**, VTP (y por qué apagarlo), DTP | Crear VLAN 10 de gestión y troncales entre el núcleo y el acceso en la réplica | **Piloto de la VLAN 10 de gestión en el switch `.6`** (si ya tienes acceso al núcleo), con IP fija de gestión en lugar de DHCP |
| 20–22 | STP y RSTP, PortFast, BPDU Guard, EtherChannel | Provocar un bucle **solo en la réplica** | Revisar el root bridge real; PortFast y BPDU Guard en puertos de usuario |
| 23–26 | **Enrutamiento entre VLANs**, rutas estáticas, OSPF, HSRP; capacidades reales de capa 3 del 2960X | Router-on-a-stick frente a SVI | Decidir la arquitectura de enrutamiento (ver la Fase 3) |
| 27–28 | NAT/PAT, DHCP relay (`ip helper-address`), NTP, **SNMP v1/v2c frente a v3**, Syslog | DHCP central con relay para varias VLANs | **Migrar a SNMPv3** y retirar la comunidad conocida; fuente NTP |
| 29–30 | Seguridad: ACL, port security, DHCP snooping (frente a DHCP no autorizados), DAI, AAA | Bloquear un DHCP falso con DHCP snooping | Plan para eliminar el segundo DHCP del TP-Link |
| 31 | Wi-Fi empresarial: WLC frente a gestión en la nube, SSID por VLAN, WPA2/WPA3 | AP con 2 SSID en 2 VLANs | Mapear SSID y VLANs en FortiEdge Cloud |
| 32 | Automatización de red: REST, JSON/YAML, Ansible `cisco.ios` | Recolectar `show version` de los switches con Ansible | Inventario automático de los switches |
| 33–36 | **Consolidación**: reconstruir la réplica segmentada desde cero; resolver fallas inyectadas | | |
| 37–39 | Simulacros y examen | | |

### Pista Sistemas
- Escalar el proyecto de gestión: **los 14 portátiles Maker**, luego la primera sala de All-in-One y después las demás.
- **NetBird** (redes overlay sobre WireGuard): modelo de seguridad, ACL por grupos, mínimo privilegio.
- Wake-on-LAN entre VLANs: por qué el *magic packet* no cruza VLANs y cómo resolverlo (relay o un agente en la VLAN de destino).

### Certificación
- **Material gratuito:** Jeremy's IT Lab completo, NetAcad (*SRWE* y *ENSA*) y Packet Tracer.
- *Opcional (de pago):* el examen CCNA 200-301 y los simulacros Boson ExSim-Max. Es una inversión personal; verifica el precio y la versión vigente en cisco.com antes de reservar. Si NetAcad lo ofrece en tu región, puede haber descuento en el examen al completar sus cursos.

**Hito de salida:** CCNA aprobado (o, si no presentas el examen, un simulacro gratuito por encima del 85 %), réplica segmentada funcionando, SNMPv3 en producción y Ansible desplegado en la sala Maker.

---

## Fase 3: Diseño de la red del colegio (semanas 40–49)

**Entregable estrella: propuesta de rediseño de la red del CAJHH**, lista para presentar a directivas.

### Decisiones de diseño que debes poder justificar
1. **Dónde vive la capa 3.** Como el router del operador está bloqueado, las VLANs nuevas necesitan un dispositivo propio. Opciones:
   - **OPNsense o pfSense** (libres) en un mini-PC entre el router del operador y la LAN: enruta entre VLANs, aplica firewall y NAT y gestiona el **failover con Starlink** (multi-WAN). Es la opción más alineada con la política de software libre.
   - Enrutamiento con SVIs en el 2960X: más simple, pero con límites de rutas y de seguridad entre VLANs, y el router del operador necesitaría rutas de retorno que no puedes configurar.
2. **Plan de VLANs y direcciones:** gestión, administrativos, docentes, salas de sistemas, Maker, estudiantes en Wi-Fi, invitados, impresoras y cámaras o IoT.
3. **Wi-Fi:** cobertura frente a capacidad por salón, plan de canales, reemplazo o complemento de los FortiAP (con FortiEdge Cloud) frente a Omada (EAP610/650), y retiro de los routers domésticos.
4. **Equipos en fin de vida:** reemplazo del SG200 descontinuado; switch de acceso sin IP de gestión.
5. **Cableado:** corrección de los enlaces a 10/100; normas **TIA-568, TIA-569, TIA-606** (etiquetado) y TIA-607.
6. **Despliegue de imágenes en la red segmentada:** PXE, DHCP relay e **IGMP snooping** para multicast de Clonezilla.
7. **Plan de migración por fases** con rollback: mismo estilo de pilotos que ya usas (1 switch, luego una zona, luego todo).

### Recursos (gratuitos)
- Cisco Validated Designs de campus, charlas de Cisco Live (*on-demand library*) y documentación de OPNsense.
- Guías de cableado de fabricantes (Panduit o Siemon).
- *Opcional (de pago):* *Top-Down Network Design* (Priscilla Oppenheimer).

---

## Fase 4: Seguridad, operación y monitoreo (semanas 50–61)

Todo con herramientas libres:
- **OPNsense en producción** (si se aprueba): VLANs, reglas entre segmentos, red de invitados aislada y multi-WAN con Starlink.
- **Hardening de switches:** VLAN de gestión dedicada, SSH v2 solamente, AAA local, `login block-for`, sin servicios innecesarios y banners.
- **Filtrado de contenido por DNS** para estudiantes (AdGuard Home o Pi-hole).
- **Monitoreo:** LibreNMS o Zabbix con SNMPv3, alertas y syslog centralizado. Reemplaza y amplía `monitor_red.ps1` y `ancho_banda_snmp.py`.
- **Respaldos automáticos** de configuraciones con Oxidized en una VM o contenedor **dentro de la LAN**, con versionado en Git privado.
- **802.1X / WPA2-Enterprise** con FreeRADIUS. Evalúa la integración con Google Workspace.
- **Operación:** runbooks, control de cambios, ventanas de mantenimiento y registro de incidentes.

**Hito de salida:** red segmentada, monitoreada y respaldada automáticamente, con runbooks que otra persona podría seguir.

---

## Fase 5: Especialización (semana 62 en adelante)

| Ruta | Encaje contigo | Certificación (opcional, de pago) |
|---|---|---|
| **Automatización de red** (recomendada) | Une tu perfil de desarrollador con redes | Cisco CCNA Automation (antes DevNet Associate); Python con Netmiko y NAPALM |
| **Cisco Enterprise** | Profundidad en switching y routing | CCNP Enterprise (ENCOR y ENARSI) |
| **Wi-Fi** | El problema más visible en un colegio | CWNA |
| **Seguridad y firewalls** | Si OPNsense y Fortinet pasan a ser centrales | Fortinet FCP |
| **Linux e infraestructura** | Servicios autoalojados | LFCS |

---

## Tareas reales del colegio → tema → fase

| Tarea | Tema que necesitas | Fase |
|---|---|---|
| Rotar la credencial expuesta y montar la bóveda | Gestión de credenciales | 0 |
| Recuperar el acceso al switch núcleo | Recuperación de contraseña en Cisco, ventanas de mantenimiento | 0 |
| Respaldar configuraciones | CLI básica (`show`) | 0 |
| Corregir equipos que negocian a 10/100 | Ethernet, dúplex, cableado | 1 |
| Explicar el problema de la red plana | Dominios de broadcast, segmentación | 1 |
| Resolver el segundo DHCP o doble NAT del TP-Link | DHCP, NAT, DHCP snooping | 1–2 |
| Recorrido y mapa de cobertura Wi-Fi | RF básica, canales, roaming | 1 |
| Activar LLDP | IOS práctico | 1 |
| Piloto con el portátil Asus (Sysprep, Clonezilla y Ansible) | Imagen de Windows, Ansible para Windows | 1 |
| VLAN 10 de gestión en el switch `.6` | VLANs, troncales, IP de gestión | 2 |
| Migrar a SNMPv3 | SNMP | 2 |
| Escalar la gestión de equipos a la sala Maker y las salas de sistemas | Ansible, Semaphore, NetBird, WoL | 2 |
| Elegir el dispositivo de capa 3 y el failover con Starlink | Routing, NAT, firewall, multi-WAN | 3 |
| Propuesta de rediseño completa | Diseño de redes | 3 |
| Monitoreo y respaldos automáticos | LibreNMS/Zabbix, Oxidized | 4 |

---

## Adaptación a "cualquier entorno"

| Entorno | Rasgos clave de diseño |
|---|---|
| **Hogar / SOHO** | Router todo en uno, 1–2 VLANs, Wi-Fi mesh |
| **Pyme / oficina** | Collapsed core, firewall dedicado, VLANs por área, VPN, respaldo de ISP |
| **Colegio / campus** | Alta densidad Wi-Fi, filtrado de contenido, estudiantes aislados, salas con despliegue de imágenes |
| **Empresa multisede** | Tres capas, OSPF, VPN site-to-site o SD-WAN, NOC |
| **Industrial / IoT** | Segmentación estricta OT/IT, alta disponibilidad |
| **Data center** | Spine-leaf, 10/25/100G, automatización |

---

## Línea de tiempo resumida

```
Sem  1–3   ███ Fase 0  Credenciales, respaldos y réplica
Sem  4–15  ████████████ Fase 1  Fundamentos, Wi-Fi básico y piloto Asus
Sem 16–39  ████████████████████████ Fase 2  CCNA y VLAN de gestión ➜ EXAMEN (opcional)
Sem 40–49  ██████████ Fase 3  Rediseño de la red del colegio ➜ PROPUESTA
Sem 50–61  ████████████ Fase 4  Seguridad, monitoreo y respaldos automáticos
Sem 62+    ███... Fase 5  Automatización de red y especialización
```

## Reglas de oro en la red real

1. **Hasta la semana 13: solo comandos `show`** en producción.
2. Ningún cambio sin autorización, respaldo previo, ensayo en la réplica y plan de rollback.
3. En cambios remotos riesgosos, usa `reload in 10` y cancélalo con `reload cancel` si todo salió bien.
4. Haz los cambios en ventanas de mantenimiento, avisando a los usuarios.
5. **Nunca compartas contraseñas en chats ni en documentos**, tampoco con agentes de IA. Usa la bóveda.
6. Nunca subas a Git configuraciones con claves o comunidades SNMP.
7. Documenta antes, durante y después.

---

## Seguimiento de progreso

- [ ] Fase 0: credencial rotada, bóveda, acceso al núcleo resuelto, respaldos y réplica
- [ ] Fase 1: diagnóstico repetido, mapa Wi-Fi, LLDP activo y playbook en el Asus piloto
- [ ] Fase 2: VLAN de gestión, SNMPv3, sala Maker gestionada y CCNA (opcional)
- [ ] Fase 3: propuesta de rediseño presentada a directivas
- [ ] Fase 4: red segmentada, monitoreada y con respaldos automáticos
- [ ] Fase 5: ruta de especialización elegida
