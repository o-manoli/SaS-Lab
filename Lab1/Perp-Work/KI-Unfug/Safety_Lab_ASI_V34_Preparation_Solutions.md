# Safety_Lab_ASI_V34 – Preparation Tasks: Worked Solutions and Study Notes

**Based on:** *Safety_Lab_ASI_V34*, version Ve3.4 (10/2026), Chapter 4, pages 10–12; *Standard_ASI* lecture, version 1.9 (10/2026); and *ASI_Safety* lecture, version 1.9.3 (10/2026).

**Purpose:** This document turns the preparation requirements into study notes and gives a worked solution for the ASSU timing/state-machine exercise. It also identifies where each point can be checked in the source materials.

> **Scope note:** Chapter 4 does not provide six separate written questions with model answers. It lists six topics that students must prepare from lectures or additional documents. The explanations below summarize the uploaded lecture material. For CODESYS, the Safety Monitor hardware and ASiMon, the lab manual points to additional manuals on Moodle; those manuals were not included in the uploaded ZIP, so their contents are not invented here.

---

## Contents

1. [Preparation topic 1 – Fail-safe systems](#1-preparation-topic-1--fail-safe-systems)
2. [Preparation topic 2 – Standard AS-i technology](#2-preparation-topic-2--standard-as-i-technology)
3. [Preparation topic 3 – AS-i Safety at Work](#3-preparation-topic-3--as-i-safety-at-work)
4. [Preparation topic 4 – CODESYS PLC technology](#4-preparation-topic-4--codesys-plc-technology)
5. [Preparation topic 5 – AS-i Safety Monitor hardware](#5-preparation-topic-5--as-i-safety-monitor-hardware)
6. [Preparation topic 6 – ASiMon configuration software](#6-preparation-topic-6--asimon-configuration-software)
7. [Worked exercise – ASSU acknowledgement signal](#7-worked-exercise--assu-acknowledgement-signal)
8. [Quick revision sheet](#8-quick-revision-sheet)
9. [Where to find the sources](#9-where-to-find-the-sources)

---

# 1. Preparation topic 1 – Fail-safe systems

**What the lab asks:** Basic understanding of Fail-Safe Systems, as covered in the lectures.

### 1.1 Core idea

A fail-safe safety function is intended to bring the machine or process to its defined safe condition when a safety demand or a relevant detected fault occurs. In the AS-i Safety at Work arrangement described in the lecture, the Safety Monitor evaluates the safety-related information and controls the safety-related de-energizing output circuit(s).

For the lab's simplified operating description:

- When the required safety conditions are satisfied, the safety output can be energized and the application may be permitted to run.
- When a protective device is actuated, or the safety supervision detects a relevant fault, the Safety Monitor removes the safety output permission. The dangerous function must then be stopped.

Do not confuse the ordinary PLC diagnostic display with the safety function itself. The lecture explicitly labels the PLC and standard AS-i Master as **not safety-related** in the overview diagram.

### 1.2 How AS-i Safety achieves safe transmission

The lecture calls the principle **Safety through Dynamic Transmission**:

1. A safety-related device processes a redundant, two-channel safety signal.
2. The device converts this information into a dynamic one-channel sequence for transmission.
3. The sequence travels over the ordinary AS-i communication channel, also called the **Black Channel** in the lecture.
4. The Safety Monitor checks the transmission and converts the received dynamic signal back into a redundant safety-related process image.
5. The configured safety functions are evaluated and the safety outputs are controlled.

The Safety Monitor checks for communication errors including loss, insertion, illegal repetition, request-sequence errors, corruption and delay of messages.

### 1.3 Good preparation answer

> A fail-safe system is designed to move to a safe condition when a safety demand or a relevant fault is detected. In AS-i Safety at Work, safety devices transmit dynamic safety information over the standard AS-i channel. The Safety Monitor supervises the transmission, reconstructs the redundant safety-related process image, evaluates the configured safety functions and switches the safety-related outputs to the safe state when required. The standard PLC is used for ordinary control and diagnostics; it is not the safety controller in this arrangement.

**Where to find it:**

- `ASI_Safety.pdf`, slides 4–9: safety system overview, mixed standard/safety operation, basic features and dynamic transmission.
- `ASI_Safety.pdf`, slides 16 and 19: communication on the bus and transmission errors.
- `ASI_Safety.pdf`, slides 22–24: function blocks, µPLC structure and reaction times.
- `Safety_Lab_ASI_V34.pdf`, Section 3.1, page 6: basic description of the laboratory safety function.

---

# 2. Preparation topic 2 – Standard AS-i technology

**What the lab asks:** Understand AS-i Standard Technology from the lectures.

### 2.1 Definition and purpose

AS-i means **Actuator Sensor Interface**. The lecture presents it as a field-level bus system for connecting binary sensors and actuators to a control unit, normally a PLC or a gateway.

### 2.2 Basic architecture

A basic standard AS-i system consists of:

- Host/control unit, usually a PLC or gateway.
- AS-i Master.
- AS-i power supply.
- Two-conductor AS-i bus cable.
- AS-i devices such as position switches, light barriers and I/O modules.

The AS-i Master communicates with the devices using **Master-Follower** communication. The lecture describes the cyclic mechanism as **Controller-Follower Polling**.

### 2.3 Standard system properties stated in the lecture

| Property | Lecture value or description |
|---|---|
| Communication | Cyclic Controller-Follower Polling |
| Bus topology | Tree; not ring or mesh |
| Cable | Unshielded, two-conductor flat cable, 2 × 1.5 mm² |
| Power and data | Shared over one two-conductor cable |
| Standard devices | Up to 31 |
| Extended A/B devices | Up to 62 |
| Maximum cable length | 100 m; up to 300 m when repeaters are used |
| Standard-device maximum cycle time | 5 ms (as stated on the lecture slide) |

### 2.4 Device connection methods

The lecture shows two common arrangements:

1. **Conventional sensors/actuators through an I/O module.** The module provides the AS-i device interface for ordinary 24 V DC input/output devices.
2. **Sensor or actuator with an integrated AS-i device IC.** The device electronics are integrated into the sensor/actuator housing.

The slide on AS-i device technology explains that I/O and ID codes define the function of device data bits.

### 2.5 Good preparation answer

> AS-i (Actuator Sensor Interface) is a fieldbus for connecting binary sensors and actuators to a control unit. The PLC or gateway communicates through an AS-i Master. The Master cyclically polls the devices using Controller-Follower communication. Standard AS-i uses a two-conductor flat cable for both power and data. The standard system supports up to 31 standard devices; extended A/B addressing can support up to 62 devices. The bus topology is a tree.

**Where to find it:**

- `Standard_ASI.pdf`, slide 5: system overview and field devices.
- `Standard_ASI.pdf`, slide 6: block diagram and Master-Follower communication.
- `Standard_ASI.pdf`, slide 7: bus topology.
- `Standard_ASI.pdf`, slides 9–10: basic system data, addressing and cycle information.
- `Standard_ASI.pdf`, slides 11–14: device technology, power supply and data transmission.

---

# 3. Preparation topic 3 – AS-i Safety at Work

**What the lab asks:** Understand AS-i Safety-at-Work Technology from the lectures.

### 3.1 Standard AS-i and safety-related devices on one bus

The lecture explains that operational components and safety-related components can operate on the same AS-i line. A special safety PLC, special AS-i Master or special power supply is not required for the described architecture. A standard Master and the ordinary operational PLC can provide diagnostics, but they do not perform the safety function.

### 3.2 Safety-related devices shown in the lecture

Examples include:

- Emergency Stop buttons.
- Position switches and guard-door switches.
- Safety light curtains and safety light barriers.
- Two-hand controls.
- Door locks.
- Electronic Device Monitoring (EDM).

The lab system uses a light curtain, a guard-door switch, an emergency stop and acknowledgement push buttons. A non-contact door switch is added in a later task.

### 3.3 Dynamic transmission and the Black Channel

The lecture's basic principle can be summarized as:

`Redundant two-channel sensor information → dynamic one-channel AS-i sequence → Safety Monitor → redundant safety-related process image`

The ordinary AS-i communication channel is called the **Black Channel**. Safety is achieved by the additional dynamic encoding and supervision at the safety-related device and Safety Monitor, not because the ordinary communication channel itself is a safety-rated channel.

### 3.4 Role of the Safety Monitor

The Safety Monitor:

- Supervises the safety devices.
- Monitors communication on the bus.
- Reconstructs the redundant safety-related process image.
- Executes configured output functions using function blocks.
- Controls one or two two-channel safety-related de-energizing output circuits, depending on the monitor/configuration.
- Provides diagnostic information through the PLC or configuration software.

The lecture lists configurable functions such as Stop Categories 0 and 1, EDM and Restart Lock.

### 3.5 Good preparation answer

> AS-i Safety at Work allows standard operational devices and binary safety-related devices to share one AS-i system. A safety-related device converts redundant two-channel information into a dynamic sequence. This sequence is transmitted over the ordinary AS-i channel, known as the Black Channel. The Safety Monitor supervises the transmission, reconstructs the redundant safety process image, executes the configured safety logic and controls the safety outputs. The standard PLC may provide diagnostics but is not the safety controller.

**Where to find it:**

- `ASI_Safety.pdf`, slides 4–7: architecture, mixed operation, safety components and basic features.
- `ASI_Safety.pdf`, slides 8–14: dynamic transmission, Black Channel and safety-related devices.
- `ASI_Safety.pdf`, slides 15–24: Safety Monitor, communication monitoring, function blocks and reaction times.
- `Safety_Lab_ASI_V34.pdf`, Section 3.1, page 6, and Section 3.2, pages 7–9.

---

# 4. Preparation topic 4 – CODESYS PLC technology

**What the lab asks:** Basic understanding of CODESYS PLC technology; the manual refers students to additional documents.

### 4.1 What CODESYS does in this laboratory

The lab uses **CODESYS V2.3** as the PLC programming/development environment. The provided PLC project is `Previous.pro` and is stored in the `Project00_Backup` directory.

The manual states that the PLC program does not need to be changed during the laboratory. CODESYS is used to open and rebuild the provided project, connect to the PLC, inspect the PLC configuration and detected AS-i slaves, start the PLC and observe diagnostics.

### 4.2 Practical menu sequence to recognize

The lab manual gives this sequence in Section 5.1.2:

1. Start CODESYS V2.3 from Windows Start → 3S Software → CoDeSys V2.3.
2. Open `Previous.pro` from `Project00_Backup`.
3. Select **Project → Rebuild all**.
4. Connect using **Online → Login**.
5. Inspect **Resources → PLC Configuration** for the AS-i slave configuration.
6. Use **Online → Run** when instructed to start the PLC.
7. Use the `Safety` visualization for the non-safety-related diagnostic display where required in later tasks.

### 4.3 What you should understand before the lab

- A PLC project contains the application and its configuration.
- Rebuilding checks/compiles the project.
- Login establishes the online connection to the PLC.
- PLC Configuration is where the projected and detected hardware/slave configuration is inspected.
- Run starts execution of the PLC application.
- The PLC visualization is diagnostic; do not treat it as the safety function.

### 4.4 Good preparation answer

> CODESYS V2.3 is the PLC development environment used in the laboratory. The supplied `Previous.pro` project is opened and rebuilt, then CODESYS is connected to the PLC using Online → Login. The PLC Configuration is used to inspect the AS-i Master and detected slaves. The PLC is started using Online → Run. The PLC visualization provides ordinary diagnostic information; the AS-i Safety Monitor performs the safety-related function.

**Where to find it:**

- `Safety_Lab_ASI_V34.pdf`, Section 2.2, page 4: additional documents and recommended software setup.
- `Safety_Lab_ASI_V34.pdf`, Section 5.1.2, pages 13–15: CODESYS start, project opening, rebuild, login, PLC configuration and run.
- Reference [4], page 28: *User Manual for PLC Programming with CoDeSys 2.3*, 3S Smart Software Solutions GmbH, May 2011.

**Resource availability note:** The CODESYS user manual is cited by the lab manual but is not present in the uploaded ZIP. Look for it in the Moodle course's additional documents.

---

# 5. Preparation topic 5 – AS-i Safety Monitor hardware

**What the lab asks:** Understand the hardware of the AS-i Monitor; the manual refers students to additional documents.

### 5.1 Main function

The lecture describes the Safety Monitor as the **safety-related actuator**. It supervises safety devices and controls the safety-related de-energizing output circuit(s).

### 5.2 Main capabilities shown in the lecture

- Supervises all safety devices on the system.
- Provides one or two two-channel safety-related output circuits, depending on the device/configuration.
- Allows multiple monitors on one AS-i system.
- Is configured using PC-based software.
- Provides diagnostics through the PLC or configuration software.
- Uses configurable function blocks for output switching functions such as Stop Categories 0 and 1, EDM and Restart Lock.

### 5.3 Communication supervision

The Safety Monitor checks the communication on the AS-i line. The lecture lists these error types:

1. Loss of a message.
2. Insertion of a message.
3. Illegal repetition of a Master request.
4. Sequence error of Master requests.
5. Corruption of a message.
6. Delaying of a message.

### 5.4 Wiring terms shown in the lecture

The lecture's wiring example names these terminals/signals:

| Label | Description in lecture example |
|---|---|
| AS-i+ / AS-i− | AS-i bus |
| L+ / M | +24 V DC power supply |
| FE | Functional earth/ground |
| 1.Y1 | EDM 1 |
| 1.Y2 | Start 1 / Start input |
| 1.13 / 1.14 | OSSD 1 |
| 1.23 / 1.24 | OSSD 2 |
| 1.32 | Auxiliary output “Safety On” |

This is the lecture's wiring sample. Always use the actual hardware documentation and supervisor instructions for the installed monitor rather than assuming every terminal arrangement is identical.

### 5.5 Good preparation answer

> The AS-i Safety Monitor supervises all safety devices and controls the safety-related output circuits. Its configuration is created with PC software. The monitor checks AS-i communication for missing, inserted, repeated, out-of-sequence, corrupted or delayed messages. Its configured function blocks determine the output behavior, for example restart lock or EDM. Diagnostics can be obtained through the PLC or configuration software.

**Where to find it:**

- `ASI_Safety.pdf`, slides 15–20: Safety Monitor, wiring sample, block diagram and transmission supervision.
- `ASI_Safety.pdf`, slides 22–24: function blocks, µPLC and reaction times.
- `Safety_Lab_ASI_V34.pdf`, Figure 3-1, page 5, and Section 3.1, page 6: installed lab hardware and safety function.
- Reference [1], page 28: Leuze electronic, *ASM1, ASM1E, ASM2E AS-i Safety Monitor – Connecting and Operating Instructions*, February 2009.

**Resource availability note:** The separate Safety Monitor operating instructions are cited by the lab manual but are not present in the uploaded ZIP. Look for them in Moodle's additional documents.

---

# 6. Preparation topic 6 – ASiMon configuration software

**What the lab asks:** Understand the ASiMon configuration software; the manual refers students to additional documents.

### 6.1 What ASiMon is used for

ASiMon is the PC-based software used to configure the AS-i Safety Monitor. The lecture describes a graphics-oriented configuration based on function blocks.

### 6.2 Typical configuration procedure from the lecture

1. Configure the projected system in ASiMon.
2. Set the AS-i address of the monitor for diagnostics.
3. Set the AS-i addresses of the input devices.
4. Design the required safety functions using µPLC function blocks.
5. Validate and document the configuration (Path 1 documents in this laboratory).
6. Download the configuration from the PC to the monitor via the serial interface.
7. Teach-In the code sequences of the safety devices during initial operation, as required.
8. Retransfer/read the configuration log from the monitor to the PC in a different format.
9. Compare the retransfer with the Path 1 configuration, validate and document it (Path 2).
10. Test the effectiveness of the safety functions.

The lecture states that configuration is to be performed by a safety officer. In the lab, follow the supervisor's authorization and password instructions.

### 6.3 Path 1 and Path 2 – what they mean

**Path 1 – PC configuration and download**

- Create the graphical configuration in ASiMon.
- Check the configuration.
- Print/export the configuration text and graphical view.
- Download it to the Safety Monitor.
- Teach the code sequences when prompted.

**Path 2 – retransfer and countercheck**

- Request/retrieve the configuration log from the Safety Monitor.
- Save the log as text and print it to PDF as directed in the lab manual.
- Compare the retrieved information with Path 1.
- Validate the retrieved configuration and save its documentation.

### 6.4 Good preparation answer

> ASiMon is the PC-based graphical configuration software for the AS-i Safety Monitor. It is used to set monitor and input-device addresses, create safety functions from µPLC function blocks, check and document the configuration, download it to the monitor and retrieve the configuration log. Path 1 documents the PC configuration and download. Path 2 retrieves the monitor's configuration log in a different format and provides an independent countercheck and validation.

**Where to find it:**

- `ASI_Safety.pdf`, slides 22 and 27–29: graphical function blocks, configuration, download, retransfer, initial operation and Teach-In.
- `Safety_Lab_ASI_V34.pdf`, Section 3.2, pages 7–9: safety application setup and validation paths.
- `Safety_Lab_ASI_V34.pdf`, Section 5.1.4, pages 16–18: ASiMon upload/backup and Path 1/Path 2 procedure.
- Reference [2], page 28: Leuze electronic, *asimon – Configuration Software for AS-i Safety Monitor ASM1/ASM1E/ASM2E, Version 3.05, User's Guide*, August 2012.

**Resource availability note:** The ASiMon User's Guide is cited by the lab manual but is not present in the uploaded ZIP. Look for it in Moodle's additional documents.

---

# 7. Worked exercise – ASSU acknowledgement signal

**Source:** `Safety_Lab_ASI_V34.pdf`, Section 4.1, pages 10–12, Figures 4-1 to 4-4 and Tables 4-1 to 4-3.

This is the explicit written preparation exercise in Chapter 4.

## 7.1 What ASSU means

ASSU = **Acknowledgement Signal Supervising Unit**.

The lab manual states that the ASSU is part of the Device Control Unit of the Safety Monitor's µPLC. It has:

- One input: `INP`.
- One output: `OUT`.
- Three timers: `Tim0`, `Tim1` and `Tim2`.

The purpose is to supervise the timing of an acknowledgement push button so that a short, too-early or too-long activation is not accepted as a valid acknowledgement.

## 7.2 Timing conditions from Figure 4-1

A successful acknowledgement must follow this sequence:

1. The input must be released (`INP = 0`) for at least `Tim0MIN` before the press.
2. The input must then be pressed (`INP = 1`) for at least `Tim1MIN`.
3. The press must not last until `Tim1MAX` expires. In other words, the release must occur before the maximum pressing time is reached.
4. After the valid release, `OUT` is ON for exactly the pulse width `Tim2`.
5. When `Tim2` expires, `OUT` is reset to OFF.

In inequalities:

- Release period: `t >= Tim0MIN`.
- Press period: `t >= Tim1MIN` and `t < Tim1MAX`.
- Output pulse: `OUT = ON` for `t = Tim2`.

The manual does not give numeric timer values in this exercise; do not invent values.

## 7.3 Table 4-1 – Events and actions

### Events

| Event | Definition |
|---|---|
| E1 | Rising edge of INP signal (button pressed) |
| E2 | Falling edge of INP signal (button released) |
| E3 | Tim0 expired (`t >= Tim0MIN`) |
| E4 | Tim1 reached `Tim1MIN` |
| E5 | Tim1 reached `Tim1MAX` / expired |
| E6 | Tim2 expired |

### Actions

| Action | Definition |
|---|---|
| A0 | Reset and start Tim0 |
| A1 | Reset and start Tim1 |
| A2 | Reset and start Tim2 |
| A3 | Reset OUT signal to `OUT = OFF` |
| A4 | Set OUT signal to `OUT = ON` |
| A5 | Stop all timers Tim0, Tim1 and Tim2 |

## 7.4 Figure 4-2 – States of the finite state machine

| State | Name | INP indicated in figure | Meaning |
|---|---|---|---|
| Z0 | Blocked | ON | Invalid sequence; blocked state |
| Z1 | Released | OFF | Input is released; release-time supervision |
| Z2 | Wait for E1 | OFF | Minimum release time has elapsed; wait for button press |
| Z3 | Wait T1MIN | ON | Button is pressed; wait for minimum press time |
| Z4 | Wait for E2 | ON | Minimum press time has elapsed; wait for release |
| Z5 | ImpulseGen | — | Acknowledgement pulse is generated; OUT = ON |

**Important rule printed in the manual:** `OUT` is ON only while the FSM is in state `ImpulseGen` (Z5).

## 7.5 Table 4-2 – All FSM transitions

| Transition | From state | Trigger | To state | Action |
|---|---|---|---|---|
| T0 | Initial | PUR | Z0 | Reset and setup |
| T1 | Z0 | E2 | Z1 | A0 |
| T2 | Z1 | E3 | Z2 | A5 |
| T3 | Z2 | E1 | Z3 | A1 |
| T4 | Z3 | E4 | Z4 | No action stated |
| T5 | Z4 | E2 | Z5 | A2, A4 |
| T6 | Z5 | E6 and INP = OFF | Z1 | A3, A0 |
| T7 | Z5 | E6 and INP = ON | Z0 | A3 |
| T8 | Z1 | E1 | Z0 | A5 |
| T9 | Z3 | E2 | Z1 | A0 |
| T10 | Z4 | E5 | Z0 | A5 |

### How to reason about the error transitions

- **T8 – Pressed too early:** If the button is pressed while the FSM is still in Z1 (before Tim0 has expired), the machine enters Z0 (Blocked).
- **T9 – Released too early:** If the button is released from Z3 before Tim1MIN is reached, the machine returns to Z1. No acknowledgement pulse is generated.
- **T10 – Held too long:** If Tim1MAX expires while the machine is in Z4, it enters Z0 (Blocked).

## 7.6 Figure 4-3 – Test 1: successful acknowledgement

Follow the input trace from left to right. The initial state shown in Table 4-3 is Z1 – Released.

1. **Z1 – Released:** INP is OFF. Tim0 is supervised.
2. **Z2 – Wait for E1:** E3 occurs; the minimum release time has elapsed.
3. **Z3 – Wait T1MIN:** E1 occurs; the button is pressed and Tim1 starts.
4. **Z4 – Wait for E2:** E4 occurs; the minimum press time has been reached.
5. **Z5 – ImpulseGen:** E2 occurs before Tim1MAX; the button is released in the permitted window. Actions A2 and A4 start Tim2 and set OUT ON.
6. **Z1 – Released:** E6 occurs while INP is OFF. T6 resets OUT and returns to Z1.

### Completed Table 4-3 – Figure 4-3 / Test 1

| Number | FSM state | OUT signal |
|---:|---|---|
| 1 | Z1 – Released | OFF |
| 2 | Z2 – Wait for E1 | OFF |
| 3 | Z3 – Wait T1MIN | OFF |
| 4 | Z4 – Wait for E2 | OFF |
| 5 | Z5 – ImpulseGen | **ON** |
| 6 | Z1 – Released | OFF |

**Result:** Test 1 is successful. `OUT` is ON only during Z5, for the Tim2 pulse duration.

## 7.7 Figure 4-4 – Test 2: invalid acknowledgement attempts

Follow the INP trace from left to right. The starting state given in Table 4-3 is Z1 – Released.

1. **Z1 – Released:** The input is released; Tim0 is running.
2. **Z2 – Wait for E1:** E3 occurs; the required release time has elapsed.
3. **Z3 – Wait T1MIN:** E1 occurs; the first press starts Tim1.
4. **Z1 – Released:** E2 occurs before E4 / Tim1MIN. The first press is too short, so T9 returns to Z1 without an acknowledgement.
5. **Z0 – Blocked:** The next E1 occurs before the new Tim0 release interval has elapsed. T8 blocks the FSM.
6. **Z1 – Released:** E2 occurs. T1 moves the FSM from Z0 to Z1 and starts Tim0 again.
7. **Z2 – Wait for E1:** E3 occurs; the minimum release time has elapsed.
8. **Z3 – Wait T1MIN:** E1 occurs; the next press starts Tim1.
9. **Z4 – Wait for E2:** E4 occurs; the minimum pressing time has been reached.
10. **Z0 – Blocked:** E5 occurs before the button is released. The press exceeded Tim1MAX, so T10 blocks the FSM.

### Completed Table 4-3 – Figure 4-4 / Test 2

| Number | FSM state | OUT signal | Reason for transition |
|---:|---|---|---|
| 1 | Z1 – Released | OFF | Initial released condition |
| 2 | Z2 – Wait for E1 | OFF | Tim0MIN expires (E3) |
| 3 | Z3 – Wait T1MIN | OFF | Button pressed (E1) |
| 4 | Z1 – Released | OFF | First press released too early (E2 before E4) |
| 5 | Z0 – Blocked | OFF | Button pressed before Tim0MIN expires (E1) |
| 6 | Z1 – Released | OFF | Button released (E2) |
| 7 | Z2 – Wait for E1 | OFF | Tim0MIN expires again (E3) |
| 8 | Z3 – Wait T1MIN | OFF | Button pressed again (E1) |
| 9 | Z4 – Wait for E2 | OFF | Tim1MIN reached (E4) |
| 10 | Z0 – Blocked | OFF | Tim1MAX expires before release (E5) |

**Result:** Test 2 is unsuccessful. The first press is too short, the following press is too early, and the final press is held too long. The FSM never enters Z5, so `OUT` remains OFF throughout Test 2.

---

# 8. Quick revision sheet

| Item | Remember this |
|---|---|
| AS-i | Actuator Sensor Interface |
| Standard AS-i communication | Cyclic Controller-Follower Polling |
| AS-i topology | Tree |
| Standard cable | Unshielded two-conductor flat cable |
| Standard device capacity | Up to 31 standard devices |
| AS-i Safety transmission | Redundant two-channel input → dynamic sequence → Safety Monitor |
| Black Channel | Ordinary communication channel; safety is added by dynamic transmission and supervision |
| Safety Monitor | Supervises devices/communication and controls safety outputs |
| CODESYS | PLC IDE; the lab uses V2.3 and the supplied `Previous.pro` project |
| ASiMon | PC-based graphical Safety Monitor configuration tool |
| Path 1 | Configure/document/download |
| Path 2 | Retrieve configuration log, compare, validate/document |
| ASSU input/output | INP and OUT |
| ASSU timers | Tim0, Tim1, Tim2 |
| Valid press | At least Tim1MIN and before Tim1MAX expires |
| OUT = ON | Only in Z5 – ImpulseGen |
| Test 1 | Successful; reaches Z5 and produces a Tim2 pulse |
| Test 2 | Unsuccessful; ends in Z0 and OUT stays OFF |

---

# 9. Where to find the sources

## Files already present in the uploaded package

| File | What to use it for |
|---|---|
| `Safety_Lab_ASI_V34.pdf` | Main lab manual; Chapter 4 and ASSU exercise; practical lab procedures; references |
| `Standard_ASI.pdf` | Standard AS-i lecture |
| `ASI_Safety.pdf` | Fail-safe / AS-i Safety at Work lecture |
| `Safety_Lab.zip` | Project directory structure, `Previous.pro` and ASiMon starter project files |

## Additional documents cited by the lab manual

The lab manual says the additional documents are available in the Moodle course's **Safety** section for the courses **Dependable Systems** and **Safety and Security**. The manual's references on page 28 identify:

1. Leuze electronic, *ASM1, ASM1E, ASM2E AS-i Safety Monitor – Connecting and Operating Instructions (Short Description)*, February 2009.
2. Leuze electronic, *asimon – Configuration Software for AS-i Safety Monitor ASM1/ASM1E/ASM2E, Version 3.05 – User's Guide*, August 2012.
3. ifm electronic, *Basic device manual AS-i controller_e*, May 2011.
4. 3S Smart Software Solutions GmbH, *User Manual for PLC Programming with CoDeSys 2.3*, May 2011.

These separate manuals were not included in the uploaded ZIP. Use the Moodle materials for their detailed hardware/software instructions.

## Relevant lab manual page map

| Page(s) | Content |
|---|---|
| 4 | Additional documents and project data (Section 2.2) |
| 5–9 | Laboratory system, safety function and safety application setup |
| 10 | Six preparation topics; ASSU timing specification (Figure 4-1) |
| 11 | ASSU events/actions (Table 4-1), FSM (Figure 4-2), transitions (Table 4-2) |
| 12 | ASSU Test 1 and Test 2 (Figures 4-3 and 4-4), answer table (Table 4-3) |
| 13–15 | CODESYS and PLC initial checks |
| 16–18 | ASiMon backup and Path 1/Path 2 documentation |
| 28 | Bibliography / reference manuals |

---

## Final preparation checklist

- [ ] Read the six preparation topics in Chapter 4, page 10.
- [ ] Review Standard AS-i slides 5–14.
- [ ] Review AS-i Safety slides 4–24 and 27–29.
- [ ] Locate the additional CODESYS, Safety Monitor and ASiMon manuals on Moodle.
- [ ] Learn the ASSU timing conditions from Figure 4-1.
- [ ] Memorize Events E1–E6 and Actions A0–A5 from Table 4-1.
- [ ] Understand the six FSM states in Figure 4-2.
- [ ] Complete Table 4-3 for Test 1 using the sequence in Section 7.6.
- [ ] Complete Table 4-3 for Test 2 using the sequence in Section 7.7.

**Most important ASSU rule:** The acknowledgement output is generated only after a valid release–press–release sequence. `OUT` is ON only in `Z5 – ImpulseGen`.
