# Safety Lab – AS-i Safety at Work (V3.4) Checklist & Guide

This guide covers the complete preparatory exercises and laboratory tasks for **Safety_Lab_ASI_V34** ("AS-i Safety at Work"), starting with the Acknowledgement Signal Supervising Unit (ASSU) Finite State Machine (FSM) in Section 4 and continuing through all practical tasks in Section 5.

---

## 1. Preparation Checklist & ASSU Finite State Machine (Section 4)

Before operating the hardware in the lab, review fail-safe principles, AS-i standard/safety concepts, CODESYS V2.3, ASiMon, and the safety monitor hardware. Pay special attention to **Section 4.1 (Acknowledgement Signal Supervising Unit – ASSU)**.

### Preparation Checklist

- [ ] Review fail-safe systems, AS-i standard bus operation, and AS-i Safety at Work ("black channel" dynamic code transfer + safety monitor).
- [ ] Familiarize yourself with CODESYS V2.3, ASiMon 3 configuration software, and the AS-i Safety Monitor hardware/terminals.
- [ ] Complete the **ASSU timing and FSM exercise** (Table 4-2 and Table 4-3).

### ASSU Timing & FSM Walkthrough (Section 4.1)

In the ASSU timing model, `INP` is the acknowledgement input (e.g., push button), `OUT` is ON only while in state **Z5: ImpulseGen** for pulse width $Tim2$, and timers $Tim0$, $Tim1$, $Tim2$ enforce timing constraints:

- Before pressing (`E1`, rising edge), `INP` must stay released (`OFF`) for at least $Tim0_{MIN}$ (`E3` = `Tim0` expired).
- Once pressed (`E1`), $Tim1$ starts; $Tim1_{MIN}$ (`E4`) is the minimum hold time before a valid release (`E2`, falling edge) generates the `OUT` pulse (`A2`, `A4`), while exceeding $Tim1_{MAX}$ (`E5`) causes a timing violation.

#### Completed Table 4-2: Transitions, Triggering Events, and Actions

| Transition | Triggered by Event | Related Action (if any) |
| :--------- | :----------------- | :---------------------- |
| **T0**     | `PUR`              | Reset and Setup         |
| **T1**     | `E2`               | `A0`                    |
| **T2**     | `E3`               | `A5`                    |
| **T3**     | `E1`               | `A1`                    |
| **T4**     | `E4`               | _(none)_                |
| **T5**     | `E2`               | `A2, A4`                |
| **T6**     | `E6 & (INP = OFF)` | `A3, A0`                |
| **T7**     | `E6 & (INP = ON)`  | `A3`                    |
| **T8**     | `E1`               | `A5`                    |
| **T9**     | `E2`               | `A0`                    |
| **T10**    | `E5`               | `A5`                    |

#### How to Complete Table 4-3 (Figures 4-3 and 4-4)

Trace each vertical dashed time marker from left to right starting at **Z1: Released (`OUT = OFF`)**:

1. **Figure 4-3 (Test 1):**
   - Starts in **Z1: Released** (`OUT = OFF`).
   - After $Tim0_{MIN}$ elapses (`E3`, **T2**), the FSM enters **Z2: Wait for E1** (`OUT = OFF`).
   - When `INP` goes `ON` (`E1`, **T3**), it enters **Z3: Wait T1_min** (`OUT = OFF`).
   - Because `INP` is released (`E2`) _before_ $Tim1_{MIN}$ expires, **T9** triggers back to **Z1: Released** (`OUT = OFF`), and no `OUT` pulse occurs.
2. **Figure 4-4 (Test 2):**
   - Starts in **Z1: Released** (`OUT = OFF`), transitions via **T2** ($Tim0_{MIN}$ expired) to **Z2: Wait for E1** (`OUT = OFF`).
   - **First `ON` pulse:** Enters **Z3: Wait T1_min** (**T3**), but is released before $Tim1_{MIN}$ expires (**T9** back to **Z1: Released**, `OUT = OFF`).
   - **Second `ON` pulse:** Occurs before $Tim0_{MIN}$ completes its full post-release interval (**T8** to **Z0: Blocked**, `OUT = OFF`), then releases via **T1** back to **Z1: Released** (`OUT = OFF`).
   - **Third `ON` pulse:** After $Tim0_{MIN}$ expires (**T2** $\rightarrow$ **Z2: Wait for E1**), `INP` goes `ON` (**T3** $\rightarrow$ **Z3: Wait T1_min**), stays `ON` past $Tim1_{MIN}$ (**T4** $\rightarrow$ **Z4: Wait for E2**), and stays `ON` past $Tim1_{MAX}$ (`E5`, **T10** $\rightarrow$ **Z0: Blocked**, `OUT = OFF`), preventing a valid `OUT` pulse.

---

## 2. Lab Startup, Task 1 & Task 2 Checklist (Sections 5, 5.1, 5.2)

### Preparing Steps & Task 1 Checklist (`Project00_Backup` & `Project01_Default`)

- [ ] Switch on the **2 white switches** behind the PC screen first; **keep the 2 red AS-i system switches OFF** initially.
- [ ] Log into your university account, open Moodle (`SafSec/DepSys (TIB6)`), and create `D:\temp\<myname>\Safety_Lab\` with the provided directory structure.
- [ ] Switch on the **2 red switches** on the AS-i system.
- [ ] **5.1.1 Installation Check:** Verify cable **A** (Ethernet patch cable to PLC) and cable **B** (RS232 RJ45-to-SubD-9 cable to AS-i Safety Monitor). Test the existing `"Previous"` safety function (hand through light curtain, pull safety door latch) and report any issues to the supervisor.
- [ ] **5.1.2 CODESYS V2.3 & PLC Check:**
  - Pin CODESYS V2.3 to the quick launch bar.
  - Open `D:\temp\<myname>\Safety_Lab\Project00_Backup\Previous.pro` and run **Project → Rebuild all**.
  - Log in (`Online`), handle any projection dialog (`Download to PLC` if needed), project detected slaves (`Project all` if mismatched), and start with **Online → Run**.
  - Record LEDs in **Figure 5-3** and **Figure 5-5**.
- [ ] **5.1.3 Slave Address Table (Table 5-1):** Toggle devices (Emergency Stop, door switch, light curtain, optosensors) and observe the CODESYS AS-i device list (`0`/`1` bits) to fill in **Table 5-1** (leave ESPE Door Switch #7 as not connected yet). Show Table 5-1 to the supervisor.
- [ ] **5.1.4 Backup `"Previous"` in ASiMon:**
  - Launch ASiMon 3 (pin to quick launch bar, close start assistant if shown).
  - Stop the monitor (`Monitor → Stop`, password: `asimon` — **never change this password**).
  - Upload via `Monitor -> PC ...` and save:
    - `...\Project00_Backup\Previous.AS3`
    - `...\Project00_Backup\PATH1_Previous_Text.PDF` (`File → Print → Configuration as text ...`)
    - `...\Project00_Backup\PATH1_Previous_Graphic.PDF` (`File → Print → Active window as graphic`)
    - `...\Project00_Backup\PATH2_Previous_Config.TXT` (`Monitor → Configuration log → Request`, then `Save as ..`)
    - `...\Project00_Backup\PATH2_Previous_Config.PDF` (print the `.TXT` file to PDF preserving line breaks; do **not** use ASiMon's broken `Print PDF` log button).
- [ ] **5.1.5 Default Project (`Project01_Default`):**
  - Open `Default.AS3`, run `Edit → Check configuration`, export `PATH1_Default_Text.PDF` and `PATH1_Default_Graphic.PDF`.
  - Download (`Monitor → [PC -> Monitor ...]`) and teach code sequences.
  - Stop the dialog exceptionally (`"Not Validated"`), save `PATH2_Default_Config_NonVal.TXT` and `.PDF`.
  - Validate (`Monitor → Validate` using your university account name and password) and save `PATH2_Default_Config.TXT` and `.PDF`.
  - Run effectiveness tests (light curtain, safety door, E-Stop), record LEDs in **Figure 5-7** for OSSD ON and OSSD OFF (keep button pressed during Case 2), and show the supervisor.

### Task 2 Checklist (`Project02_NewApp`)

- [ ] Keep `Previous.pro` running on the PLC.
- [ ] Restart ASiMon, choose **New configuration**, enter a title including your workplace number (e.g., `Project_02-WPxx_...`), select `one OSSD`, check **Safe** and **Standard** slave addresses in **Information bus** from Table 5-1 (excluding monitor addresses `28..31`), and set diagnosis/monitor base address appropriately.
- [ ] Drag and drop safety inputs (light curtain, EM door switch, emergency stop—use `dependent` for E-Stop and verify switching types), start block (`Monitored start - standard slave` on push button `M` per Section 4.1 timing), and `Stop category 0` OSSD, naming components with your workplace number.
- [ ] Run `Edit → Check configuration` (`"The configuration is correct!"`), save `NewApp.AS3`, generate `PATH1_NewApp_Text.PDF` and `PATH1_NewApp_Graphic.PDF`, download + teach codes, retransfer and validate Path 2, save `PATH2_NewApp_Config.TXT` and `PATH2_NewApp_Config.PDF`, and re-save `NewApp.AS3`.
- [ ] Perform **Test of Effectiveness** (**Table 5-2**) using push button `M` for monitored restart and verifying each safety device switches the system OFF.
- [ ] Test all 8 combinations in **Table 5-3** using the PLC visualization (`Visualizations → Safety`) and record the `SYSTEM_HOLD` color; show results to the supervisor, then save and exit ASiMon.

---

## 3. Tasks 3–5 & Final Report Checklist (Sections 5.3, 5.4, 5.5)

### Task 3 Checklist (`Project03_AddDev`)

- [ ] Copy `NewApp.AS3` to `D:\temp\<myname>\Safety_Lab\Project03_AddDev\AddDev.AS3`, restart ASiMon, and open `AddDev.AS3`.
- [ ] Connect the **ESPE Door Switch** (non-contact sensor #7) to the AS-i line, project/check it in CODESYS, and complete **Table 5-1**.
- [ ] Configure it in ASiMon with:
  - **Name:** `ESPE Door Switch, WP xx`
  - **Type:** `Dependent`
  - **Start-up test:** `no`
  - **Synchronisation Time:** `0,1 s`
  - **Debouncing:** `No Debouncing`
  - **Local Acknowledgement:** `No`
- [ ] Complete all **11 steps** in **Table 5-4** with your initials, save `PATH1_AddDev_Text.PDF`, `PATH1_AddDev_Graphic.PDF`, `PATH2_AddDev_Config.TXT`, and `PATH2_AddDev_Config.PDF`, save/exit ASiMon, and show the supervisor.

### Task 4 Checklist (`Project04_EnhApp`)

- [ ] Copy `AddDev.AS3` to `D:\temp\<myname>\Safety_Lab\Project04_EnhApp\EnhApp.AS3`, restart ASiMon, and open `EnhApp.AS3`.
- [ ] **5.4.2 Channel Synchronization & Error Handling:**
  - Set the EM Door Switch synchronization time to `0.1 s`, download/retransfer/validate, and start the system.
  - Slowly pull out and reinsert the latch after stop; document how to restart (dependent channel sync error requires opening both channels completely / full cycle to clear the fault before restarting).
  - Repeat with `forced` synchronization; document how to clear the fatal lock/error state (requires a full **Power-On Reset / cold restart** or explicit error unlock/service reset of the Safety Monitor).
  - Generate `EnhApp_2` Path 1 & Path 2 files (`3 PDF` + `1 TXT`), save `EnhApp_2.AS3`, restart ASiMon, and reopen `EnhApp.AS3`.
- [ ] **5.4.3 Start-Up Test:**
  - Enable **Start-up test** on the ESPE Door Switch, download/retransfer/validate.
  - Perform `ON-OFF-ON` before starting, record the ASiMon graphical state (yellow/blinking indicator showing start-up test requested until cycled).
  - Generate `EnhApp_3` Path 1 & Path 2 files (`4 files`), and save `EnhApp_3.AS3` and `EnhApp_4.AS3`.
- [ ] **5.4.4 Local Acknowledgement:**
  - Enable **Local acknowledgement** on the ESPE Door Switch using push button `(+)` from Table 5-1, download/retransfer/validate.
  - Test acknowledging with `(+)` before starting with `(M)`, record results.
  - Generate `Project04_EnhApp_4` / `EnhApp_4` Path 1 & Path 2 files (`4 files`), save `EnhApp_4.AS3`, exit ASiMon, and show the supervisor.

### Section 5.5 Finalizing, Audit Table & Required Report Attachments

- [ ] **5.5.1–5.5.2 Reload (`Project05_Reload`):**
  - Restart ASiMon, open `Project00_Backup\Previous.AS3`, download/retransfer/validate.
  - Save `PATH2_Reload_Config.TXT` and `PATH2_Reload_Config.PDF` in `Project05_Reload`.
  - Compare against `PATH2_Previous_Config.PDF` and fill in the `0009 DOWNLOAD TIME` and `0010 VALIDATED` audit table and comments (`COUNT` increments with each validation, `CODE` stays identical if configuration is unchanged). Show the supervisor.
- [ ] **5.5.3 Backup & Single-PDF Report Upload (within 7 days):**
  - Zip the entire `Safety_Lab` directory to both your university account and external storage.
  - Write/label the filename onto each of the **23 required PDFs** (do **not** include `.TXT`, `.pro`, or `.AS3` files in the report) and merge into **one single PDF** per group for Moodle:
    - **Task 1 (`Project00_Backup`):** `PATH1_Previous_Text.PDF`, `PATH1_Previous_Graphic.PDF`, `PATH2_Previous_Config.PDF`
    - **Task 1 (`Project01_Default`):** `PATH1_Default_Text.PDF`, `PATH1_Default_Graphic.PDF`, `PATH2_Default_Config_NonVal.PDF`, `PATH2_Default_Config.PDF`
    - **Task 2 (`Project02_NewApp`):** `PATH1_NewApp_Text.PDF`, `PATH1_NewApp_Graphic.PDF`, `PATH2_NewApp_Config.PDF`
    - **Task 3 (`Project03_AddDev`):** `PATH1_AddDev_Text.PDF`, `PATH1_AddDev_Graphic.PDF`, `PATH2_AddDev_Config.PDF`
    - **Task 4 (`Project04_EnhApp`):** `PATH1_EnhApp_2_Text.PDF`, `PATH1_EnhApp_2_Graphic.PDF`, `PATH2_EnhApp_2_Config.PDF`, `PATH1_EnhApp_3_Text.PDF`, `PATH1_EnhApp_3_Graphic.PDF`, `PATH2_EnhApp_3_Config.PDF`, `PATH1_EnhApp_4_Text.PDF`, `PATH1_EnhApp_4_Graphic.PDF`, `PATH2_EnhApp_4_Config.PDF`
    - **Task 5 (`Project05_Reload`):** `PATH2_Reload_Config.PDF`
