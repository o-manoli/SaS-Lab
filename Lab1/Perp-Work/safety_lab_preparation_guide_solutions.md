# Safety Lab – AS-i Safety at Work (V3.4) Preparation Guide & Solutions

This guide provides a step-by-step walkthrough, solutions, and exact document references for completing the preparatory tasks of **Safety_Lab_ASI_V34** (Section 4 and the initial setup steps in Section 5).

---

## 1. Pre-Lab Study Topics & Where to Find Answers (Section 4)

Before starting hardware work in the laboratory, review the six core topics listed in Section 4 using the provided lecture slides and reference manuals:

* **Fail-safe systems:**
  * **Resource:** `ASI_Safety.pdf` (Slides `ASI-Safety.7`–`ASI-Safety.13` and `ASI-Safety.18`–`ASI-Safety.25`).
  * **Key Concepts:** SIL3 / Category 4 requirements, two-channel redundant processing vs. dynamic code transmission, residual error rates ($\Lambda < 10^{-9}/\text{h}$), and system reaction times ($T_{RM} \le 40\text{ ms}$).
* **AS-i standard technology:**
  * **Resource:** `Standard_ASI.pdf` (Slides `1`–`31`).
  * **Key Concepts:** Field level of the automation pyramid, unshielded two-wire flat cable carrying both power and data, cyclic master-follower polling, Manchester II encoding, message structures, and standard/extended (`A/B`) slave profiles.
* **AS-i Safety-at-Work technology:**
  * **Resource:** `ASI_Safety.pdf` (Slides `ASI-Safety.4`–`ASI-Safety.17`) and `Safety_Lab_ASI_V34.pdf` (Sections 3.1–3.2).
  * **Key Concepts:** "Black channel" data transfer over standard AS-i bus lines, safe process image states, safety monitor µPLC function blocks, and the 8-step Path 1 / Path 2 approval and validation workflow.
* **CODESYS PLC technology:**
  * **Resource:** `Safety_Lab_ASI_V34.pdf` (Sections 5.1.2–5.1.3) and Section 6 Reference `[4]` (*User Manual for PLC Programming with CoDeSys 2.3*).
  * **Key Concepts:** Building projects, connecting online to the PLC, equalizing projections, projecting detected AS-i slaves, and inspecting live slave I/O bits.
* **Hardware of the AS-i Monitor:**
  * **Resource:** `Safety_Lab_ASI_V34.pdf` (Section 3, Figure 3-1, Figure 5-7), `ASI_Safety.pdf` (Slides `ASI-Safety.15`–`ASI-Safety.17`), and Section 6 Reference `[1]` (*ASM1, ASM1E, ASM2E AS-i Safety Monitor*).
  * **Key Concepts:** Terminal assignments (`1.13/1.14` OSSD1, `1.Y1` EDM, `1.Y2` Start), front-panel status LEDs (`AS-i`, `1 READY`, `2 ON`, `3 OFF/FAULT`), and RS232 service interface.
* **ASiMon configuration software:**
  * **Resource:** `Safety_Lab_ASI_V34.pdf` (Sections 3.2, 5.1.4–5.4) and Section 6 Reference `[2]` (*asimon - Configuration Software for AS-i Safety Monitor ASM1/ASM1E/ASM2E, Version 3.05*).
  * **Key Concepts:** Graphical Path 1 configuration, text-based Path 2 configuration log verification, code sequence teaching, and validation procedures.

---

## 2. Step-by-Step Solution for Section 4.1 (ASSU Timing & FSM)

The **Acknowledgement Signal Supervising Unit (ASSU)** inside the safety monitor's µPLC supervises acknowledgement input `INP` and generates output pulse `OUT` (pulse width $Tim2$) only while in state **Z5: ImpulseGen**.

Use `Safety_Lab_ASI_V34.pdf` pages 10–12 (Figure 4-1, Table 4-1, Figure 4-2, Table 4-2, Figures 4-3 and 4-4, Table 4-3) to complete the exercise:

### Step 1: Understand the Timing Rules (Figure 4-1)
1. **Minimum Release Time ($Tim0_{MIN}$):** Before pressing (`E1`, rising edge), `INP` must remain released (`OFF` / `0`) for at least $t \ge Tim0_{MIN}$ (`E3` = $Tim0$ expired).
2. **Valid Press Window ($Tim1_{MIN}$ to $Tim1_{MAX}$):** Once pressed (`E1`), timer $Tim1$ starts. `INP` must stay pressed (`ON` / `1`) for at least $t \ge Tim1_{MIN}$ (`E4`), but must be released (`E2`, falling edge) before $t = Tim1_{MAX}$ (`E5`).
3. **Output Pulse ($Tim2$):** A valid release (`E2`) after $Tim1_{MIN}$ and before $Tim1_{MAX}$ transitions the FSM to **Z5: ImpulseGen**, setting `OUT = ON` for duration $t = Tim2$.

### Step 2: Map Events and Actions (Table 4-1)
* **Events:**
  * `E1`: Rising Edge of `INP` Signal
  * `E2`: Falling Edge of `INP` Signal
  * `E3`: $Tim0$ Expired ($t \ge Tim0_{MIN}$)
  * `E4`: $Tim1$: $t \ge Tim1_{MIN}$
  * `E5`: $Tim1$: $t \ge Tim1_{MAX}$ (Expired)
  * `E6`: $Tim2$ Expired
* **Actions:**
  * `A0`: Reset and Start $Tim0$
  * `A1`: Reset and Start $Tim1$
  * `A2`: Reset and Start $Tim2$
  * `A3`: Reset `OUT` signal to `OUT = OFF`
  * `A4`: Set `OUT` signal to `OUT = ON`
  * `A5`: Stop all timers $Tim0$, $Tim1$, $Tim2$

### Step 3: Complete Table 4-2 (Transitions from Figure 4-2)

| Transition | Triggered by Event | Related Action (if any) |
| :--- | :--- | :--- |
| **T0** | `PUR` (Power-Up Reset) | `Reset and Setup` |
| **T1** | `E2` | `A0` |
| **T2** | `E3` | `A5` |
| **T3** | `E1` | `A1` |
| **T4** | `E4` | *(none)* |
| **T5** | `E2` | `A2, A4` |
| **T6** | `E6 & (INP = OFF)` | `A3, A0` |
| **T7** | `E6 & (INP = ON)` | `A3` |
| **T8** | `E1` | `A5` |
| **T9** | `E2` | `A0` |
| **T10** | `E5` | `A5` |

### Step 4: Trace Table 4-3 (Figures 4-3 and 4-4)

Follow each dashed vertical time boundary from left to right and match each interval to the FSM states (`Z0`–`Z5`) in Figure 4-2:

#### Figure 4-3 (Test 1) — Row-by-Row Sequence
| Number | FSM State | OUT Signal | Explanation / Triggering Transition |
| :--- | :--- | :--- | :--- |
| **1** | `Z1: Released` | `OFF` | Initial state after `INP` falls (`T1: E2`, starts $Tim0$). |
| **2** | `Z2: Wait for E1` | `OFF` | $Tim0_{MIN}$ expires (`T2: E3`). Ready for button press. |
| **3** | `Z3: Wait T1_min` | `OFF` | `INP` goes `ON` (`T3: E1`, starts $Tim1$). |
| **4** | `Z1: Released` | `OFF` | `INP` falls (`T9: E2`) **before** $Tim1_{MIN}$ expires; resets to `Z1` without generating an `OUT` pulse. |

#### Figure 4-4 (Test 2) — Row-by-Row Sequence
| Number | FSM State | OUT Signal | Explanation / Triggering Transition |
| :--- | :--- | :--- | :--- |
| **1** | `Z1: Released` | `OFF` | Initial state after `INP` falls (`T1: E2`, starts $Tim0$). |
| **2** | `Z2: Wait for E1` | `OFF` | $Tim0_{MIN}$ expires (`T2: E3`). |
| **3** | `Z3: Wait T1_min` | `OFF` | First `ON` pulse begins (`T3: E1`, starts $Tim1$). |
| **4** | `Z1: Released` | `OFF` | First pulse falls early (`T9: E2`) before $Tim1_{MIN}$ expires; restarts $Tim0$. |
| **5** | `Z0: Blocked` | `OFF` | Second `ON` pulse occurs **before** $Tim0_{MIN}$ expires (`T8: E1`). |
| **6** | `Z1: Released` | `OFF` | Second `ON` pulse falls (`T1: E2`), restarting $Tim0$. |
| **7** | `Z2: Wait for E1` | `OFF` | $Tim0_{MIN}$ expires (`T2: E3`). |
| **8** | `Z3: Wait T1_min` | `OFF` | Third `ON` pulse begins (`T3: E1`, starts $Tim1$). |
| **9** | `Z4: Wait for E2` | `OFF` | Third pulse stays `ON` past $Tim1_{MIN}$ (`T4: E4`). |
| **10** | `Z0: Blocked` | `OFF` | Third pulse stays `ON` past $Tim1_{MAX}$ (`T10: E5`), locking out `OUT` without entering `Z5: ImpulseGen`. |

> **Verification Check:** `OUT` remains `OFF` throughout both Figure 4-3 and Figure 4-4 because the FSM never reaches **Z5: ImpulseGen**.

---

## 3. Step-by-Step "Preparing Steps" at the Lab Bench (Section 5)

Execute these setup steps in exact order before beginning **Task 1** (reference `Safety_Lab_ASI_V34.pdf` Sections 2.2, 3, and 5):

1. **Power On PC and Workplace Switches:**
   * Switch on the **two white On-Off switches** located behind the PC screen.
   * **Important:** Keep the **two red switches** on the AS-i system turned **OFF** during this step.
   * *Verification:* The lab PC boots up while the AS-i rack remains unpowered.
2. **Log In and Open Moodle:**
   * Log in using your Esslingen University account.
   * Open the Moodle course `SafSec/DepSys (TIB6)` under **Safety, Lab Safety (Laborversuch)**.
   * *Verification:* You have access to the `Safety_Lab` directory/template archive and reference documents.
3. **Create the Lab Directory Structure:**
   * Create the folder `D:\temp\<myname>\Safety_Lab\` using your university username (e.g., `D:\temp\mamuit04\Safety_Lab\`).
   * Unzip the complete template and project archive into this directory.
   * *Verification:* Folders `Project00_Backup`, `Project01_Default`, `Project02_NewApp`, `Project03_AddDev`, `Project04_EnhApp`, and `Project05_Reload` are present inside `D:\temp\<myname>\Safety_Lab\`.
4. **Power On the AS-i System:**
   * Switch on the **two red switches** located on the AS-i system.
   * *Verification:* Power indicator LEDs illuminate on the 24V DC power supply, AS-i power supply, `ControllerE` PLC, and bus modules.