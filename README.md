# M.I.P.S.

A multiplayer maze game written in Java 8 / JavaFX.

## Play (one click)

Download or clone this repo, then:

- **macOS:** double-click `Run-Mac.command`.
  If macOS blocks it, right-click it, choose **Open**, then click **Open** again.
- **Windows:** double-click `Run-Windows.bat`.
  If SmartScreen warns you, click **More info**, then **Run anyway**.

On the first run, the script downloads a private copy of Java 8 with JavaFX (Azul Zulu) into a `.jdk` folder, plus Gradle and the game's libraries. This needs an internet connection and takes a few minutes. Later runs start straight away. Nothing is installed system-wide.

## How to play

Use the **arrow keys** to move and **Space** to use an item. You can change the keys in Settings (the icon in the top-right of the main menu).
Catch MIPS man, then score as many points as you can while you are him. If a ghoul catches you, you become a ghoul.
Click **Set Name** on the main menu to choose the name other players see.

## Multiplayer on the same Wi-Fi

Up to 5 players can play. Bots fill any empty places.

1. Connect every computer to the **same Wi-Fi network**. Guest or public networks that block devices from seeing each other (common in hotels and offices) won't work.
2. Start the game on every computer, using the Play section above.
3. **Host (one person):** click **Play → Multiplayer → Create game**, choose a map, then click **Continue**. Wait in the lobby.
4. **Everyone else:** click **Play → Multiplayer → Join a game**. The game finds the host automatically, and the host's *Players in Lobby* count goes up.
5. When everyone has joined, the host clicks **Start**.

If a player can't find the game:

- When your computer asks whether Java can use the network or accept incoming connections, click **Allow**. On Windows, tick **Private networks**.
- If you clicked Deny earlier:
  - **Windows:** open *Windows Security → Firewall & network protection → Allow an app through firewall* and allow **Java(TM) Platform SE binary** on Private networks.
  - **macOS:** open *System Settings → Network → Firewall → Options* and allow `java`.
- Check that your Wi-Fi is set to **Private** on Windows, not Public.
- The game uses TCP/UDP ports 3000 and 3001, plus UDP multicast on port 4445 (group 239.255.255.255).
- VPNs can get in the way, so turn them off while you play.

## Run manually

You need a Java 8 JDK that includes JavaFX, such as [Azul Zulu 8 FX](https://www.azul.com/downloads/?version=java-8-lts&package=jdk-fx). Newer Java versions do not work.

```sh
export JAVA_HOME=/path/to/zulu8-fx-jdk   # Windows: set JAVA_HOME=C:\path\to\zulu8-fx-jdk
./gradlew run                             # Windows: gradlew.bat run
```
