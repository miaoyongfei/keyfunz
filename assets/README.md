# Keyfunz 资源文件说明

## 目录结构

```
assets/
├── data/                    # 内容数据（JSON）
│   ├── invitation_codes.txt
│   ├── keyboard_keys.json
│   ├── poetry.json
│   ├── pinyin.json
│   ├── english_words.json
│   └── english_essays.json
│
├── themes/                  # 主题配置
│   ├── themes.json          # 主题定义
│   └── sounds.json          # 音效配置
│
├── images/
│   ├── backgrounds/          # 背景图片
│   │   ├── default/
│   │   ├── nba/
│   │   ├── music_star/
│   │   ├── movie_star/
│   │   ├── ancient_china/
│   │   └── peppa_pig/
│   │
│   ├── avatars/             # 角色头像
│   │   ├── default/         # 10个可爱卡通头像
│   │   ├── nba/             # 10个篮球明星头像
│   │   ├── music_star/      # 10个音乐明星头像
│   │   ├── movie_star/      # 10个电影角色头像
│   │   ├── ancient_china/   # 10个古代人物头像
│   │   └── peppa_pig/       # 10个小猪佩奇家族头像
│   │
│   └── game/                # 游戏素材
│       ├── default/
│       ├── nba/
│       ├── music_star/
│       ├── movie_star/
│       ├── ancient_china/
│       └── peppa_pig/
│
└── sounds/                  # 音效文件
    ├── typing/              # 打字音
    ├── game/                # 游戏音效
    └── ui/                  # UI音效
```

## 主题系统

### 6套预设主题

| 主题ID | 名称 | 风格 |
|---------|------|------|
| `default` | 趣味学习 | 明亮可爱的卡通风格 |
| `nba` | NBA篮球 | 篮球、运动、激情 |
| `music_star` | 音乐明星 | 舞台、灯光、节奏 |
| `movie_star` | 电影明星 | 好莱坞、光影、经典 |
| `ancient_china` | 古代人物 | 水墨、诗词、山水 |
| `peppa_pig` | 小猪佩奇 | 粉色、可爱、童趣 |

### 每套主题需要的资源

#### 1. 背景图片 (backgrounds/)

每个主题需要以下背景图：

| 文件名 | 用途 | 推荐尺寸 | 格式 |
|--------|------|----------|------|
| `splash.png` | 启动页 | 1920×1080 | PNG |
| `login.png` | 登录页 | 1920×1080 | PNG |
| `register.png` | 注册页 | 1920×1080 | PNG |
| `home.png` | 首页 | 1920×1080 | PNG |
| `typing.png` | 打字练习页 | 1920×1080 | PNG |
| `game_frog.png` | 青蛙游戏页 | 1920×1080 | PNG |
| `game_shooting.png` | 射击游戏页 | 1920×1080 | PNG |
| `stats.png` | 统计页面 | 1920×1080 | PNG |

#### 2. 角色头像 (avatars/)

每个主题需要10个头像：

```
avatars/
├── 1.png  # 头像1
├── 2.png  # 头像2
├── ...
└── 10.png # 头像10
```

推荐尺寸：256×256px，PNG透明背景

#### 3. 游戏素材 (game/)

**青蛙过河游戏**：
| 文件名 | 用途 |
|--------|------|
| `frog.png` | 青蛙角色 |
| `lily_pad.png` | 荷叶/跳板 |
| `river.png` | 河流背景 |

**射击游戏**：
| 文件名 | 用途 |
|--------|------|
| `target.png` | 靶子/目标 |
| `crosshair.png` | 准星 |
| `background.png` | 游戏背景 |

#### 4. 音效文件 (sounds/)

**打字音效**：
| 文件名 | 用途 |
|--------|------|
| `keystroke.mp3` | 按键音 (~10KB) |

**游戏音效**：
| 文件名 | 用途 |
|--------|------|
| `frog_jump.mp3` | 青蛙跳跃 |
| `hit.mp3` | 击中目标 |
| `miss.mp3` | 失误 |
| `win.mp3` | 胜利 |
| `lose.mp3` | 失败 |

**UI音效**：
| 文件名 | 用途 |
|--------|------|
| `click.mp3` | 按钮点击 |
| `success.mp3` | 成功 |
| `error.mp3` | 错误 |

## 获取资源的建议

### 图片资源

1. **卡通/可爱风格**：可在 Figma/Canva 设计，或使用免费素材站
2. **NBA风格**：NBA官方素材需授权，建议用抽象篮球元素
3. **音乐/电影风格**：可使用舞台、乐器、电影元素素材
4. **古风**：使用水墨画、山水画元素
5. **佩奇**：需官方授权，可用类似可爱卡通风格替代

### 音效资源

推荐使用免费音效网站：
- freesound.org
- soundbible.com
- mixkit.co

### 主题推荐尺寸

| 类型 | 最小尺寸 | 推荐尺寸 |
|------|----------|----------|
| 背景图 | 1280×720 | 1920×1080 |
| 头像 | 128×128 | 256×256 |
| 游戏角色 | 64×64 | 128×128 |
| 游戏背景 | 1280×720 | 1920×1080 |

## 注意事项

1. 所有图片建议使用 PNG 格式，保留透明通道
2. 背景图需要适配不同分辨率（做 9patch 或留出血区域）
3. 音效文件尽量小（<50KB），格式用 MP3 或 OGG
4. 同一主题下的所有资源风格要保持一致
5. 考虑深色/浅色模式适配
