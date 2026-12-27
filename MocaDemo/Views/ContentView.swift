import SwiftUI

struct ContentView: View {
    @State private var entered = false
    @State private var s = GameState()
    @State private var message = "欢迎来到天宫！方向键走动，靠近太白金星对话，靠近蓝妖兽战斗。"
    @State private var inBattle = false
    @State private var monsterHp = 70
    @State private var battleLog = ""

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if !entered { loginView } else { gameView(size: geo.size) }
            }
        }.ignoresSafeArea()
    }

    private var loginView: some View {
        ZStack(alignment: .bottom) {
            Image(uiImage: Assets.login).resizable().scaledToFill().ignoresSafeArea()
            LinearGradient(colors: [.clear, .black.opacity(0.8)], startPoint: .center, endPoint: .bottom).ignoresSafeArea()
            VStack(spacing: 14) {
                Text("摩卡传说").font(.system(size: 42, weight: .bold)).foregroundStyle(.white)
                Text("iOS 单机演示版 · 素材取自原 APK").foregroundStyle(.white.opacity(0.9))
                TextField("角色名", text: $s.name).multilineTextAlignment(.center).padding()
                    .background(.black.opacity(0.5)).foregroundStyle(.white).clipShape(RoundedRectangle(cornerRadius: 12))
                Button("进入游戏") { entered = true }
                    .font(.headline).padding(.horizontal, 36).padding(.vertical, 14)
                    .background(Color.orange).foregroundStyle(.white).clipShape(RoundedRectangle(cornerRadius: 14))
                Text("演示版不联网、不登录服务器").font(.footnote).foregroundStyle(.white.opacity(0.75))
            }.padding(28).padding(.bottom, 36)
        }
    }

    private func gameView(size: CGSize) -> some View {
        ZStack {
            Image(uiImage: Assets.map).resizable().scaledToFill().ignoresSafeArea()
            sprite("npc", name: "太白金星", x: 0.18, y: 0.54, w: 54, size: size)
            sprite("monster", name: "蓝妖兽 Lv.1", x: 0.74, y: 0.50, w: 90, size: size)
            sprite("player", name: s.name, x: s.x, y: s.y, w: 46, size: size)
            VStack {
                hud
                Spacer()
                Text(message).padding(12).frame(maxWidth: .infinity, alignment: .leading)
                    .background(.black.opacity(0.75)).foregroundStyle(.white).clipShape(RoundedRectangle(cornerRadius: 14)).padding(.horizontal)
                HStack(alignment: .bottom) { pad; Spacer(); actions }.padding()
            }
            if inBattle { battleOverlay }
        }
    }

    private var hud: some View {
        HStack(spacing: 10) {
            Image(uiImage: Assets.icon).resizable().frame(width: 46, height: 46).clipShape(RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 4) {
                Text("\(s.name)  Lv.\(s.level)  HP \(s.hp)/\(s.maxHp)").bold().foregroundStyle(.white)
                ProgressView(value: Double(s.hp), total: Double(s.maxHp)).tint(.red)
                ProgressView(value: Double(s.exp % 100), total: 100).tint(.green)
            }
            Text("金币 \(s.gold)").bold().foregroundStyle(.yellow)
        }.padding().background(LinearGradient(colors: [.black.opacity(0.6), .clear], startPoint: .top, endPoint: .bottom))
    }

    private func sprite(_ image: String, name: String, x: Double, y: Double, w: CGFloat, size: CGSize) -> some View {
        VStack(spacing: 2) {
            Text(name).font(.caption).padding(.horizontal, 8).padding(.vertical, 2)
                .background(.black.opacity(0.65)).foregroundStyle(.white).clipShape(Capsule())
            Image(uiImage: image == "npc" ? Assets.npc : image == "monster" ? Assets.monster : Assets.player).resizable().interpolation(.none).scaledToFit().frame(width: w)
        }.position(x: size.width * x, y: size.height * y)
    }

    private var pad: some View {
        VStack(spacing: 6) {
            Button("↑") { move(0, -0.05) }
            HStack(spacing: 6) {
                Button("←") { move(-0.06, 0) }
                Button("↓") { move(0, 0.05) }
                Button("→") { move(0.06, 0) }
            }
        }.buttonStyle(.borderedProminent).tint(.black.opacity(0.65))
    }

    private var actions: some View {
        VStack(spacing: 10) {
            Button("对话") { talk() }
            Button("战斗") { startBattle() }
            Button("吃药(\(s.potions))") { heal() }
        }.buttonStyle(.borderedProminent).tint(.orange)
    }

    private var battleOverlay: some View {
        ZStack {
            Color.black.opacity(0.5).ignoresSafeArea()
            VStack(spacing: 16) {
                Text("蓝妖兽").font(.title.bold()).foregroundStyle(.white)
                Image(uiImage: Assets.monster).resizable().interpolation(.none).scaledToFit().frame(width: 150)
                Text(battleLog).padding().frame(maxWidth: .infinity, alignment: .leading)
                    .background(.black.opacity(0.85)).foregroundStyle(.white).clipShape(RoundedRectangle(cornerRadius: 14))
                HStack {
                    Button("物理攻击") { hit(base: 14, label: "你挥剑攻击") }
                    Button("法术") { hit(base: 22, label: "你施展法术") }
                    Button("逃跑") { inBattle = false; message = "成功逃跑。" }
                }.buttonStyle(.borderedProminent).tint(.orange)
            }.padding(22)
        }
    }

    private func move(_ dx: Double, _ dy: Double) {
        s.x = min(0.92, max(0.06, s.x + dx)); s.y = min(0.78, max(0.36, s.y + dy))
    }
    private func near(_ x: Double, _ y: Double) -> Bool { abs(s.x - x) < 0.22 && abs(s.y - y) < 0.22 }
    private func talk() {
        message = near(0.18, 0.54) ? "太白金星：少侠，蓝妖兽在天宫作乱，去教训它吧！打赢有经验和金币。" : "离太白金星太远了，走近一点再对话。"
    }
    private func startBattle() {
        guard near(0.74, 0.50) else { message = "离蓝妖兽太远了，走近一点再战斗。"; return }
        monsterHp = 60 + s.level * 10; battleLog = "遭遇蓝妖兽！它张牙舞爪扑了过来。"; inBattle = true
    }
    private func hit(base: Int, label: String) {
        let d = GameEngine.damage(base: base, level: s.level); monsterHp -= d
        var t = "\(label)，造成 \(d) 点伤害。"
        if monsterHp <= 0 {
            let e = 45, g = 30 + s.level * 5; s.exp += e; s.gold += g
            t += " 蓝妖兽被打败了！经验 +\(e)，金币 +\(g)。"
            if s.exp >= s.level * 100 { s.level += 1; s.maxHp += 20; s.hp = s.maxHp; t += " 升级到 Lv.\(s.level)，气血回满！" }
            battleLog = t
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { inBattle = false }
        } else {
            let md = Int.random(in: 6...14); s.hp -= md; t += " 蓝妖兽反击，你掉了 \(md) 点气血。"
            if s.hp <= 0 {
                s.hp = s.maxHp / 2; t += " 你倒下了，被太白金星救回，气血恢复一半。"
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { inBattle = false }
            }
            battleLog = t
        }
    }
    private func heal() {
        guard s.potions > 0 else { message = "没药了。"; return }
        s.potions -= 1; s.hp = min(s.maxHp, s.hp + 50); message = "吃下金疮药，气血 +50。还剩 \(s.potions) 个。"
    }
}
