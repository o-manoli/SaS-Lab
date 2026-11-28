# Safety Laboratory – AS-i Safety at Work

## Step-by-step preparation and laboratory guide

**Based on:** `Safety_Lab_ASI_V34.pdf`, version Ve3.4 (10/2026), 28 pages, and the supplied `Safety_Lab.zip` project structure.

**Related preparation material supplied:** `ASI_Safety.pdf` and `Standard_ASI.pdf`.

> **Important:** This guide explains the sequence in the laboratory manual. It is not a substitute for the manual, supervisor instructions, the equipment manufacturer's documentation, or the safety officer's authorization. Perform all tests on the training rig under the laboratory supervisor's direction. Do not bypass, defeat, or modify a safety function. Where the manual asks you to discover a recovery or reset procedure, obtain the approved procedure from the supervisor rather than experimenting with an unknown reset.

---

## Contents

1. [Preparation before the lab](#1-preparation-before-the-lab)
2. [ASSU acknowledgement-signal exercise](#2-assu-acknowledgement-signal-exercise)
3. [Prepare the workplace and folders](#3-prepare-the-workplace-and-folders)
4. [Task 1 – Start, test, and back up the existing system](#4-task-1--start-test-and-back-up-the-existing-system)
5. [Task 2 – Create the NewApp safety application](#5-task-2--create-the-newapp-safety-application)
6. [Task 3 – Add the non-contact safety device](#6-task-3--add-the-non-contact-safety-device)
7. [Task 4 – Enhanced safety application experiments](#7-task-4--enhanced-safety-application-experiments)
8. [Task 5 – Restore the Previous application](#8-task-5--restore-the-previous-application)
9. [Final report: all 23 required PDF attachments](#9-final-report-all-23-required-pdf-attachments)
10. [Quick pre-lab and lab-day checklists](#10-quick-pre-lab-and-lab-day-checklists)
11. [Source files and figure pages](#11-source-files-and-figure-pages)

---

## 1. Preparation before the lab

The lab manual says that the following six topics are important preparation. Read the corresponding lecture material and additional documents before the practical session.

### 1.1 Fail-safe systems

A fail-safe system is designed so that the safety-related function is switched to its safe condition when the application requires it or when the safety monitor detects an error. In this lab, the manual describes the AS-i Safety Monitor switching the related contacts **ON** to permit the safety-critical function and switching them **OFF** to stop it when required by the application or when an error is detected.

Be ready to explain:

- What the safe condition is for the machine or training rig.
- Why the safety-related outputs must not remain enabled after a safety device detects a hazardous condition.
- Why a detected error must lead to the defined safe response.
- The difference between a safety function and ordinary diagnostic information.

### 1.2 AS-i standard technology

AS-i (Actuator Sensor Interface) is the bus system used by the lab rig to connect sensors and actuators to the controller/master. The manual describes the conventional AS-i system as transporting information between the involved devices and the master. The AS-i Master is integrated into the PLC.

For the practical work, understand that:

- AS-i devices have addresses that you must identify at your own workplace.
- The standard AS-i bus transfers the operational data.
- The PLC/CODESYS environment displays the detected slave devices and their switching states.
- The actual device addresses must be measured on the rig; do not copy addresses from example screenshots.

### 1.3 AS-i Safety at Work

The manual explains that the ordinary AS-i system, by itself, is not the safety function. Safety is achieved by additional functionality in the safety-related components and by supervision through the AS-i Safety Monitor. The safety-related information is transferred over the ordinary AS-i communication channel (called the **black channel** in the manual), and the Safety Monitor supervises that transfer.

The Safety Monitor:

- Evaluates the configured safety conditions.
- Switches the safety-related contacts to ON when the configured conditions permit operation.
- Switches them OFF when required by the application or when an error is detected.

![Figure 3-2 and Figure 3-3 – System block diagram and AS-i/safety layers, source manual page 6](images/manual_pages/page-06.png)

### 1.4 CODESYS PLC technology

CODESYS 2.3 is used to open and build the existing PLC project, connect to the PLC, view the AS-i slave list, and inspect the non-safety diagnostic visualization.

The lab manual explicitly says that the PLC program does **not** need to be changed during the laboratory. The same project, `Previous.pro`, remains in use. For the safety application, the PLC's controller-follower polling of the AS-i Master is required to keep communication running. The PLC visualization is used later for non-safety-related diagnostics only.

### 1.5 AS-i Safety Monitor hardware

The rig includes an AS-i Safety Monitor and safety-related sensors. The PC connects to the PLC over Ethernet and to the Safety Monitor over an RS232 connection. The manual lists monitor-related operational slave addresses 28, 29, 30 and 31; confirm the rig's device list and Table 5-1 rather than assuming any other address.

### 1.6 ASiMon configuration software

ASiMon is used to create, inspect, download, upload, document, and validate Safety Monitor configurations. You will use it to:

- Upload and back up the existing `Previous` configuration.
- Open the predefined `Default.AS3` project.
- Build the new `NewApp` project.
- Add and parameterize the additional ESPE Door Switch.
- Perform the enhanced configuration experiments.
- Retrieve the monitor's configuration log for Path 2.

### 1.7 Understand Path 1 and Path 2

The lab manual requires a two-path process with heterogeneous redundancy. The two paths use different ways of transferring and representing the configuration.

**Path 1 – graphic-oriented configuration:**

1. Requirements specification.
2. Configuration in ASiMon.
3. Path 1 validation/check.
4. Download to the monitor and teaching of the code sequences.

**Path 2 – text-oriented countercheck:**

5. Upload/retrieve the configuration from the monitor as a configuration log.
6. Validate Path 2 by comparing the returned configuration with the Path 1 configuration.

Then complete the remaining release steps:

7. Test of effectiveness.
8. Approval and release.

![Figures 3-5 and 3-6 – Example of graphic Path 1 and text-oriented Path 2 configuration, source manual page 8](images/manual_pages/page-08.png)

Do not treat “configuration checked,” “downloaded,” “validated,” “tested,” and “released” as interchangeable. They are separate steps in the manual's procedure.

![Figure 3-4 – Approval and release procedure, source manual page 7](images/manual_pages/page-07.png)

---

## 2. ASSU acknowledgement-signal exercise

**Manual section:** 4.1, pages 10–12.

The Acknowledgement Signal Supervising Unit (ASSU) supervises an acknowledgement input. The manual defines one input `INP`, one output `OUT`, and three internal timers: `Tim0`, `Tim1`, and `Tim2`.

### 2.1 Required timing sequence

For a successful acknowledgement using a push button:

1. The input must be released (`INP = 0`) for at least `Tim0MIN` before pressing.
2. The input is pressed (`INP = 1`) for at least `Tim1MIN`.
3. The press must not exceed `Tim1MAX`.
4. The input is released again.
5. The output `OUT` is ON for `Tim2` (the pulse width) and starts the safety application.

The manual recommends starting timers with entry actions and stopping/resetting them with exit actions, following the finite-state-machine (FSM) approach.

![Figure 4-1 – ASSU timing diagram, source manual page 10](images/manual_pages/page-10.png)

### 2.2 Events and actions from Table 4-1

| Event | Meaning                          | Action | Meaning               |
| ----- | -------------------------------- | ------ | --------------------- |
| E1    | Rising edge of INP               | A0     | Reset and start Tim0  |
| E2    | Falling edge of INP              | A1     | Reset and start Tim1  |
| E3    | Tim0 expired (`t ≥ Tim0MIN`)     | A2     | Reset and start Tim2  |
| E4    | Tim1 reaches `Tim1MIN`           | A3     | Set OUT = OFF         |
| E5    | Tim1 reaches `Tim1MAX` (expired) | A4     | Set OUT = ON          |
| E6    | Tim2 expired                     | A5     | Stop all three timers |

**Important:** The table above reproduces the event/action definitions as printed in the manual. Use the actual FSM transition table (Table 4-2) and the figure when tracing the exercise; do not infer a transition from the action labels alone.

### 2.3 FSM states shown in Figure 4-2

| State | Label in the manual | Input/output condition shown |
| ----- | ------------------- | ---------------------------- |
| Z0    | Blocked             | INP = ON                     |
| Z1    | Released            | INP = OFF                    |
| Z2    | Wait for E1         | INP = OFF                    |
| Z3    | Wait T1min          | INP = ON                     |
| Z4    | Wait for E2         | INP = ON                     |
| Z5    | ImpulseGen          | OUT = ON                     |

The manual states that `OUT` is ON only while the FSM is in `ImpulseGen` (Z5).

![Figure 4-2 – ASSU finite state machine and transition table, source manual page 11](images/manual_pages/page-11.png)

### 2.4 Transition table from Table 4-2

| Transition | Trigger          | Action          |
| ---------- | ---------------- | --------------- |
| T0         | PUR              | Reset and setup |
| T1         | E2               | A0              |
| T2         | E3               | A5              |
| T3         | E1               | A1              |
| T4         | E4               | None specified  |
| T5         | E2               | A2, A4          |
| T6         | E6 + (INP = OFF) | A3, A0          |
| T7         | E6 + (INP = ON)  | A3              |
| T8         | E1               | A5              |
| T9         | E2               | A0              |
| T10        | E5               | A5              |

### 2.5 How to complete Table 4-3 (Tests 1 and 2)

The manual provides the timing diagrams for Test 1 and Test 2 and asks you to enter the state sequence and the OUT value. Do the exercise by tracing the diagram from left to right:

1. Start with the state already printed in the worksheet: `Z1: Released`, `OUT = OFF`.
2. Identify the next input edge (`E1` rising or `E2` falling) or timer event (`E3`, `E4`, `E5`, `E6`).
3. Check whether the required minimum or maximum time has elapsed at that point.
4. Follow the corresponding transition in Figure 4-2.
5. Record the new FSM state.
6. Set `OUT = ON` only in `Z5: ImpulseGen`; record `OUT = OFF` in all other states.
7. Continue until the last input/timer event in the timing diagram.

Do not copy an unverified state sequence from an example or another workplace. The timing diagrams are the basis for the answers.

![Figures 4-3 and 4-4 – ASSU Test 1 and Test 2 timing diagrams and Table 4-3, source manual page 12](images/manual_pages/page-12.png)

---

## 3. Prepare the workplace and folders

### 3.1 Power-on order from the manual

1. Switch on the two **white** power switches behind the PC screen (workplace power for the PC and AS-i system).
2. **Do not switch on the red AS-i-system switches yet.**
3. Start the PC.
4. Log in with your Esslingen University account.
5. Open the relevant Moodle course and locate the lab materials.
6. Create the lab directory structure using your university account name.
7. Expand/copy the supplied directory structure into the lab directory.
8. Only after the preceding preparation, switch on the two **red** switches at the AS-i system.

### 3.2 Required directory structure

The manual's example path is:

```text
D:\temp\<myname>\Safety_Lab\
```

Replace `<myname>` with your own university account name. Keep the supplied project folders:

```text
Safety_Lab/
├── Project00_Backup/
├── Project01_Default/
├── Project02_NewApp/
├── Project03_AddDev/
├── Project04_EnhApp/
└── Project05_Reload/
```

The supplied ZIP contains the initial project files, including `Previous.pro` in `Project00_Backup` and `Default.AS3` in `Project01_Default`. The other directories are used to store project files and results created during the laboratory.

### 3.3 Add software to Quick Launch

The manual recommends adding these programs to the Quick Launch bar:

- CODESYS V2.3: Windows → Start → 3S Software → CoDeSys V2.3.
- ASiMon 3: Windows → Start → Safety at Work → ASiMon 3.

The manual also recommends exiting and restarting ASiMon when moving to another laboratory task.

---

## 4. Task 1 – Start, test, and back up the existing system

**Manual section:** 5.1, pages 13–19.

### 4.1 Test the installation

Before using either software program:

1. Check that the Ethernet cable between the PLC and PC is attached.
2. Check that the RS232 cable between the AS-i Safety Monitor and PC is attached.
3. Report unexpected connection or equipment issues to the supervisor before proceeding.
4. After the system is powered on, test the existing application named `Previous`.
5. Step through the light curtain using your hand, as permitted by the lab manual.
6. Open the safety door by pulling out the door latch (there is no physical door on the rig).

Observe the response; do not bypass the safety function.

![Figure 3-1 – Laboratory setup and identified devices, source manual page 5](images/manual_pages/page-05.png)

### 4.2 Start CODESYS and check the PLC

1. Start CODESYS V2.3.
2. Open the project in:

   ```text
   D:\temp\<myname>\Safety_Lab\Project00_Backup\
   ```

3. Open `Previous.pro`.
4. Select **Project → Rebuild all**.
5. Select **Online → Login**.
6. If communication fails, check the Ethernet patch cable and inform the supervisor. Do not keep changing unrelated settings.
7. If CODESYS asks whether to upload from the PLC or download to the PLC, choose the correct direction only after checking with the supervisor. The manual explicitly warns to ensure the direction is correct.
8. Record the PLC LED states for the existing `Previous` application in the worksheet.

![CODESYS communication and download-direction examples, source manual page 14](images/manual_pages/page-14.png)

### 4.3 Check the detected AS-i slaves

1. In CODESYS, open **Resources → PLC Configuration**.
2. Compare the **List of Detected Slaves** with the projected configuration.
3. If there are differences, use **Project all** as directed in the manual to include the detected slaves in the project.
4. After all detected slaves have been included, select **Online → Run**.
5. The manual says the PLC project is not otherwise modified during this lab; the AS-i Master polling is what is needed to keep the safety functions running.
6. Record the PLC status LEDs after the PLC is running.

![Detected AS-i slave list and PLC status LED examples, source manual page 15](images/manual_pages/page-15.png)

### 4.4 Identify the AS-i addresses – complete Table 5-1

Use the AS-i Device List in CODESYS. Expand the device fields to see the switching bits (shown as white `[0]` and blue `[1]` fields in the manual). Operate one device at a time (for example, press the Emergency Stop) and observe which device bits change.

Complete this table for your own workplace and show it to the supervisor:

| Ref. in Fig. 3-1 | Device                        | Safety or operational                       | Address/type/bit information to record                 |
| ---------------- | ----------------------------- | ------------------------------------------- | ------------------------------------------------------ |
| 2                | Optosensor 1                  | Operational                                 | Actual AS-i address, device type/extension, bit number |
| 3                | Optosensor 2                  | Operational                                 | Actual AS-i address, device type/extension, bit number |
| 4.1              | Safety Monitor                | Operational                                 | Address 28; device details as shown on rig             |
| 4.2              | Safety Monitor                | Operational                                 | Address 29; device details as shown on rig             |
| 4.3              | Safety Monitor                | Operational                                 | Address 30; device details as shown on rig             |
| 4.4              | Safety Monitor                | Operational                                 | Address 31; device details as shown on rig             |
| 5                | Light Curtain                 | Safety-related                              | Actual address and bit information                     |
| 6                | Electromechanical Door Switch | Safety-related                              | Actual address and bit information                     |
| 7                | ESPE Door Switch              | Safety-related                              | Not connected yet at this stage                        |
| 8.1              | Emergency Stop                | Safety-related                              | Actual address and bit information                     |
| 8.2              | Push Button (M)               | Operational input for acknowledgement       | Actual address and bit information                     |
| 8.3              | Push Button (+)               | Operational input for local acknowledgement | Actual address and bit information                     |

**Do not guess addresses.** The manual's sample figures may show different addresses from your workplace.

### 4.5 Start ASiMon and back up the `Previous` configuration

1. Start ASiMon 3.
2. If the Start Assistant appears, select **Cancel**.
3. Set the language to English if needed: **Extras → Sprache → English**.
4. If the Safety Monitor is running, stop it using **Monitor → Stop**. The manual says this places the application in the safe state.
5. The manual specifies the safety officer's password as `asimon` and explicitly says never to change it. Enter it only when directed by the supervisor.
6. Upload the current monitor configuration to the PC: **Monitor → PC** (monitor-to-PC upload).
7. Save the project as:

   ```text
   Project00_Backup\Previous.AS3
   ```

8. Generate Path 1 documentation:
   - **File → Print → Configuration as text** → `PATH1_Previous_Text.PDF`
   - **File → Print → Active window as graphic** → `PATH1_Previous_Graphic.PDF`

9. Retrieve the Path 2 configuration log:
   - **Monitor → Configuration log → Request**
   - **Monitor → Configuration log → Save as** → `PATH2_Previous_Config.TXT`

10. Open the TXT log in a text editor and print it to PDF as `PATH2_Previous_Config.PDF`.

> **Important printing note from the manual:** Do not use ASiMon's “Configuration log → Print PDF” function for this TXT log. The manual says it does not work properly. Print the text file from a normal text editor instead, keeping one text line per PDF line.

Keep the AS3 project, TXT log, and the three PDFs. You will use the backup in Task 5.

![ASiMon monitor control and project-transfer screenshot, source manual page 17](images/manual_pages/page-17.png)

### 4.6 Open and test the predefined `Default` project

1. In ASiMon, open:

   ```text
   Project01_Default\Default.AS3
   ```

2. Select **Edit → Check configuration**. The manual expects the configuration to be correct.
3. Inspect which components are used in this application.
4. Generate the Path 1 PDFs:
   - `PATH1_Default_Text.PDF`
   - `PATH1_Default_Graphic.PDF`
5. Download the configuration to the Safety Monitor using **Monitor → PC** (PC-to-monitor direction).
6. Confirm the teaching of the code sequences when prompted.
7. After teaching, stop at the **Not Validated** dialogue as instructed in the manual.
8. Save the unvalidated configuration log as `PATH2_Default_Config_NonVal.TXT` and print it to `PATH2_Default_Config_NonVal.PDF`.
9. Compare the returned Path 2 text with the Path 1 configuration.
10. If the comparison is correct, select **Monitor → Validate** and confirm with your university account name and the authorized password.
11. Save the validated files as `PATH2_Default_Config.TXT` and `PATH2_Default_Config.PDF`.
12. Test effectiveness by interrupting the light curtain, opening the safety door by pulling out the latch, and pressing the Emergency Stop.
13. The Default application uses **automatic start**. According to the manual, the OSSD switches ON when all safety sensors are in state ON.
14. Record the Safety Monitor LED on/off states and colors for both OSSD ON (application running) and OSSD OFF (application stopped). For the OFF case, keep the Emergency Stop button pressed as specified.
15. Show the marked Figure 5-7 and the functionality to the supervisor.

![Figure 5-7 – Safety Monitor OSSD status examples, source manual page 19](images/manual_pages/page-19.png)

---

## 5. Task 2 – Create the `NewApp` safety application

**Manual section:** 5.2, pages 20–22.

The requirement is one OSSD for a de-energizing circuit using three safety devices to supervise the dangerous part:

- Emergency Stop button.
- Light curtain.
- Mechanical (electromechanical) door switch.

Use the actual AS-i addresses from your completed Table 5-1. The manual warns that values shown in its sample figures may not match your workplace.

### 5.1 PLC preparation

No PLC software change and no AS-i slave-address change is required. Check the addresses that are actually used at your workplace.

### 5.2 Create a new ASiMon configuration

1. Exit and restart ASiMon.
2. Choose **New Configuration** in the Start Assistant or select **File → New**.
3. Step through the **Information about monitor and bus** registers.
4. Enter a meaningful application name and component names. Include your workplace number in the names; the manual gives an example such as `Project_02-WP10_04.12.2024`.
5. In the bus information register, mark all used device addresses from Table 5-1, excluding the monitor addresses 28–31 as directed by the manual.
6. Add the required devices by dragging them from the yellow toolbar on the left into the graphical configuration area.
7. Configure the two-channel safety inputs using the correct switching type for each device. The manual specifically says to use **Dependent** for the Emergency Stop button.
8. Configure the OSSD/output for the required stop category shown in the lab example and verify that it matches the intended de-energizing circuit.
9. Select **Edit → Check configuration**. The expected message is `The configuration is correct!`.
10. Save the project as `Project02_NewApp\NewApp.AS3`.
11. Print Path 1:
    - `PATH1_NewApp_Text.PDF`
    - `PATH1_NewApp_Graphic.PDF`

![ASiMon monitor/bus information and address setup examples, source manual page 20](images/manual_pages/page-20.png)

![ASiMon sensor, OSSD, and final graphical configuration examples, source manual page 21](images/manual_pages/page-21.png)

### 5.3 Download, teach, retrieve, and validate

1. Download the configuration to the monitor (PC-to-monitor direction).
2. Teach the code sequences when prompted.
3. Retrieve the configuration log from the monitor using **Monitor → Configuration log → Request**.
4. Save the TXT log as `PATH2_NewApp_Config.TXT`.
5. Compare the Path 2 text configuration with Path 1.
6. Validate Path 2 if the comparison is correct.
7. Print the TXT file to `PATH2_NewApp_Config.PDF` using a text editor, not ASiMon's log-print function.
8. Save the ASiMon project again as `NewApp.AS3`.

### 5.4 Test effectiveness and release

The NewApp configuration uses **Monitored Start**. After a safety interruption, the acknowledgement must be given manually using push button **M** below the Emergency Stop. The acknowledgement must follow the timing specification in Section 4.1.

For each of the following devices:

1. Activate the safety device.
2. Confirm that the application switches to the safe state and that the OSSD switches OFF.
3. Restore the device condition.
4. Provide the required acknowledgement with M as instructed.
5. Confirm that restart is possible only when the configured requirements are satisfied.
6. Record the result in Table 5-2.

| Test | Device         | Result: did the OSSD switch OFF? |
| ---: | -------------- | -------------------------------- |
|    1 | Light Curtain  | Record actual result             |
|    2 | Door Switch    | Record actual result             |
|    3 | Emergency Stop | Record actual result             |

Show the results to the supervisor.

### 5.5 Check the non-safety PLC diagnostic visualization

1. In CODESYS, open **Visualizations → Safety**.
2. Test all eight input combinations shown below.
3. Record the color of `SYSTEM_HOLD` for each case.
4. Use this information only for diagnostics. The manual explicitly states that it is non-safety-related information.

| Test | Light Curtain | Door Switch | Emergency Stop | `SYSTEM_HOLD` color |
| ---: | ------------- | ----------- | -------------- | ------------------- |
|    1 | OFF           | OFF         | OFF            | Record              |
|    2 | OFF           | OFF         | ON             | Record              |
|    3 | OFF           | ON          | OFF            | Record              |
|    4 | OFF           | ON          | ON             | Record              |
|    5 | ON            | OFF         | OFF            | Record              |
|    6 | ON            | OFF         | ON             | Record              |
|    7 | ON            | ON          | OFF            | Record              |
|    8 | ON            | ON          | ON             | Record              |

Show your results to the supervisor, save the project, and exit ASiMon.

---

## 6. Task 3 – Add the non-contact safety device

**Manual section:** 5.3, page 23.

This task adds the previously unconnected non-contact ESPE Door Switch as safety sensor number 4.

### 6.1 Prepare the copy

1. Copy `Project02_NewApp\NewApp.AS3` to `Project03_AddDev\AddDev.AS3`.
2. Restart ASiMon.
3. Open `AddDev.AS3`.

### 6.2 Connect and identify the additional sensor

1. Under supervisor direction, connect the non-contact sensor to the AS-i line.
2. Add it to the CODESYS configuration.
3. Determine its actual AS-i address using the CODESYS device list.
4. Complete the missing entry for device 7 in Table 5-1.

### 6.3 Configure the ESPE Door Switch

The manual specifies these parameters:

| Parameter             | Required setting                                               |
| --------------------- | -------------------------------------------------------------- |
| Name                  | `ESPE Door Switch, WP xx` (replace `xx` with workplace number) |
| Type                  | Dependent                                                      |
| Start-up test         | No                                                             |
| Synchronisation Time  | 0.1 s                                                          |
| Debouncing            | No                                                             |
| Local Acknowledgement | No                                                             |

### 6.4 Complete the 11 implementation steps

Initial each line in the original lab worksheet after completing the step:

| Step | Description                                    |
| ---: | ---------------------------------------------- |
|    1 | ASiMon configuration changed and saved         |
|    2 | Path 1 documentation generated                 |
|    3 | Path 1 documentation validated                 |
|    4 | Configuration downloaded to the Safety Monitor |
|    5 | Code sequences taught                          |
|    6 | Configuration log retransferred                |
|    7 | Path 2 configuration validated                 |
|    8 | Path 2 documentation generated                 |
|    9 | All documents saved to the related directory   |
|   10 | Test of effectiveness done                     |
|   11 | Release of machine with changed application    |

Generate the full Path 1 and Path 2 documentation (four files total: two Path 1 PDFs, one Path 2 TXT, and one Path 2 PDF). The three PDF files are added to the report. Save the project and show the results to the supervisor.

---

## 7. Task 4 – Enhanced safety application experiments

**Manual section:** 5.4, pages 24–25.

### 7.1 Prepare the `EnhApp` project

1. Copy `Project03_AddDev\AddDev.AS3` to `Project04_EnhApp\EnhApp.AS3`.
2. Restart ASiMon.
3. Open `EnhApp.AS3`.
4. Store the generated files and project variants in `Project04_EnhApp`.

The manual says this task requires 12 files named `EnhApp_?.*` plus three additional project files in that directory.

### 7.2 Experiment 1 – Channel synchronization and error handling

The manual lists three synchronization types for the two channels of redundant sensors:

- Forced.
- Dependent.
- Independent.

It also notes that subtypes include debouncing and start-up test.

**Dependent synchronization test:**

1. Select the Electromechanical Door Switch in the graphical configuration.
2. Open its device parameters by double-clicking its graphic.
3. Set the synchronization time to **0.1 s**.
4. Save the configuration.
5. Transfer it to the monitor, retrieve it again, and validate it.
6. Start the application.
7. Slowly pull out the actuator (door latch). As soon as the application stops, hold the actuator in that position and then push it back.
8. The manual says that, if the sequence is performed successfully, the application will be blocked and cannot be restarted immediately.
9. Ask the supervisor to demonstrate the approved restart procedure and record it in the report. Do not try undocumented reset or bypass methods.

**Forced synchronization test:**

1. Change the synchronization type to Forced under supervision.
2. Repeat the test as directed by the lab manual.
3. Record the observed result.
4. The manual describes a forced-channel synchronization error as a fatal system error that locks the application. Ask the supervisor for the authorized recovery/unlock procedure; do not bypass the safety function.

Save the resulting project variant as `EnhApp_2.AS3`. Generate the Path 1 and Path 2 documents for `EnhApp_2` (four files: two Path 1 PDFs, Path 2 TXT, and Path 2 PDF). Exit and restart ASiMon, then open the base `EnhApp.AS3` again as stated in the manual.

### 7.3 Experiment 2 – Start-up test

1. Select the ESPE Door Switch in the graphical configuration.
2. Double-click it to open the device parameters.
3. Activate **Start-up test**.
4. Save the configuration.
5. Transfer it to the monitor, retrieve the configuration log, compare, and validate.
6. Before starting the application, perform the start-up test by switching the sensor **ON → OFF → ON**.
7. Observe the ASiMon graphical monitor and describe what is displayed in the report.

Generate the four Path 1/Path 2 documents for `EnhApp_3`, and save the project as `EnhApp_3.AS3`. Then save a further copy as `EnhApp_4.AS3` for the next experiment.

### 7.4 Experiment 3 – Local acknowledgement

The laboratory uses push button **(+)** below the Emergency Stop as the local acknowledgement device.

1. Open `EnhApp_4.AS3`.
2. Select the ESPE Door Switch and open its parameters.
3. Activate **Local acknowledgement**.
4. Select the device type, AS-i address, and bit address corresponding to push button (+) using your own Table 5-1.
5. Save the configuration.
6. Transfer it to the monitor, retrieve the log, compare Path 2 with Path 1, and validate.
7. Start the application. The local acknowledgement must be provided before the application can start.
8. Record the test result.
9. Generate the four Path 1/Path 2 documents for `EnhApp_4` and save the project as `EnhApp_4.AS3`.
10. Show the results to the supervisor and exit ASiMon.

![Task 4 – enhanced application experiment instructions, source manual page 24](images/manual_pages/page-24.png)

---

## 8. Task 5 – Restore the `Previous` application

**Manual section:** 5.5, pages 25–26.

The final task is to reload the original safety application that you backed up in `Project00_Backup`.

### 8.1 Reload and validate

1. Restart ASiMon.
2. Select **Open Configuration** or **File → Open**.
3. Open `Project00_Backup\Previous.AS3`.
4. Step through the configuration as done in the earlier tasks.
5. Retrieve the Path 2 configuration log from the monitor.
6. Save the text file as `Project05_Reload\PATH2_Reload_Config.TXT`.
7. Print the TXT file to `Project05_Reload\PATH2_Reload_Config.PDF` using a text editor.
8. Validate the configuration.
9. Compare the reloaded configuration with the original `Project00_Backup\PATH2_Previous_Config.PDF`.
10. If everything is correct, release the application as directed by the supervisor.

### 8.2 Compare the validation information

From the original and reloaded Path 2 documents, record:

- Download time (line `0009`).
- Validation time (line `0010`).
- Validated by (user/account name).
- Validation code.
- Validation count.

Then answer the manual's questions:

- Number of configuration changes.
- Time passed between downloads.
- Time passed between validations.
- Persons involved.
- Your comment on the differences.

The manual explains that these log details may be relevant when investigating whether an incident was associated with a failure or manipulation of the safety application.

Show the comparison to the supervisor.

---

## 9. Final report: all 23 required PDF attachments

The manual requires **23 PDF files** in the final report. The Path 2 TXT files and project files (`.pro`, `.AS3`) are retained in the working folders but are **not** attached to the report as PDFs.

### Task 1 – Project00_Backup

- [ ] `Project00_Backup\PATH1_Previous_Text.PDF`
- [ ] `Project00_Backup\PATH1_Previous_Graphic.PDF`
- [ ] `Project00_Backup\PATH2_Previous_Config.PDF`

### Task 1 – Project01_Default

- [ ] `Project01_Default\PATH1_Default_Text.PDF`
- [ ] `Project01_Default\PATH1_Default_Graphic.PDF`
- [ ] `Project01_Default\PATH2_Default_Config_NonVal.PDF`
- [ ] `Project01_Default\PATH2_Default_Config.PDF`

### Task 2 – Project02_NewApp

- [ ] `Project02_NewApp\PATH1_NewApp_Text.PDF`
- [ ] `Project02_NewApp\PATH1_NewApp_Graphic.PDF`
- [ ] `Project02_NewApp\PATH2_NewApp_Config.PDF`

### Task 3 – Project03_AddDev

- [ ] `Project03_AddDev\PATH1_AddDev_Text.PDF`
- [ ] `Project03_AddDev\PATH1_AddDev_Graphic.PDF`
- [ ] `Project03_AddDev\PATH2_AddDev_Config.PDF`

### Task 4 – Project04_EnhApp

- [ ] `Project04_EnhApp\PATH1_EnhApp_2_Text.PDF`
- [ ] `Project04_EnhApp\PATH1_EnhApp_2_Graphic.PDF`
- [ ] `Project04_EnhApp\PATH2_EnhApp_2_Config.PDF`
- [ ] `Project04_EnhApp\PATH1_EnhApp_3_Text.PDF`
- [ ] `Project04_EnhApp\PATH1_EnhApp_3_Graphic.PDF`
- [ ] `Project04_EnhApp\PATH2_EnhApp_3_Config.PDF`
- [ ] `Project04_EnhApp\PATH1_EnhApp_4_Text.PDF`
- [ ] `Project04_EnhApp\PATH1_EnhApp_4_Graphic.PDF`
- [ ] `Project04_EnhApp\PATH2_EnhApp_4_Config.PDF`

### Task 5 – Project05_Reload

- [ ] `Project05_Reload\PATH2_Reload_Config.PDF`

**Total: 23 PDF attachments.**

The manual recommends compressing the complete data structure and making two copies: one in your Esslingen University account and one on external storage. Submit one completed report per group of two students to the specified Moodle course within **7 days after the laboratory date**.

![Final attachment list shown in the source manual, page 27](images/manual_pages/page-27.png)

---

## 10. Quick pre-lab and lab-day checklists

### Before the lab

- [ ] Review fail-safe systems.
- [ ] Review standard AS-i technology.
- [ ] Review AS-i Safety at Work.
- [ ] Review CODESYS PLC technology.
- [ ] Review the AS-i Safety Monitor hardware.
- [ ] Review ASiMon.
- [ ] Understand Path 1 and Path 2.
- [ ] Understand ASSU timers, events, actions, and states.
- [ ] Work through Figures 4-3 and 4-4 using the Figure 4-2 FSM.
- [ ] Know the project folder structure and required file naming.

### At the laboratory

- [ ] Switch on the two white power switches only.
- [ ] Leave the red AS-i system switches OFF until the PC and folders are ready.
- [ ] Log in and create the directory structure.
- [ ] Switch on the red AS-i system switches.
- [ ] Check Ethernet and RS232 connections.
- [ ] Verify `Previous.pro` in CODESYS and record PLC LEDs.
- [ ] Compare detected/projected AS-i slaves and use Project all if needed.
- [ ] Identify actual addresses and complete Table 5-1.
- [ ] Back up `Previous.AS3` and create the initial Path 1/Path 2 documentation.
- [ ] Complete each task in order and show results to the supervisor at the requested checkpoints.
- [ ] Save both project files and requested TXT/PDF outputs in the matching project folder.
- [ ] Check all 23 report PDFs before submission.

---

## 11. Source files and figure pages

This guide's workflow and names follow the uploaded **Safety_Lab_ASI_V34.pdf**, version Ve3.4 (10/2026), and the supplied **Safety_Lab.zip** template structure. The manual-page images in `images/manual_pages/` are local rendered page references from the lab manual, so they remain available when this folder is moved or unzipped.

Other uploaded preparation references:

- `ASI_Safety.pdf`
- `Standard_ASI.pdf`

For device-specific parameter meanings, monitor operation, or detailed software behavior not fully explained in the lab instruction, consult the additional documents and ask the laboratory supervisor.
