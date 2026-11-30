// 卒業研究 中間発表ポスター（JIS B1）
// ビルド: typst compile --font-path <フォントのディレクトリ> poster.typ
#set page(
  paper: "jis-b1",
  margin: (top: 2cm, bottom: 2cm, left: 3cm, right: 3cm),
)

#set text(font: "Noto Sans CJK JP", size: 28pt, lang: "ja")

// 配色（参考ポスターと同じ水色1色）
#let light = rgb(200, 230, 255, 255)

#show link: it => {
  text(rgb("#0088ff"))[
    #it
  ]
}

#show figure.where(
  kind: table
): set figure.caption(position: top)

// ───────────── タイトル ─────────────
#align(center)[
  #box(fill: light, inset: (top: 2cm, bottom: 2cm), width: 100%)[
    = #text(48pt)[
      コミュニティ参加型郷土芸能デジタルアーカイブプラットフォームの試作
    ]
    #v(1cm)
    #text(weight: "bold")[村上研究室　f22123　5J28　中村晴]
  ]
]

// ポスター番号（左上。レイアウトには影響しない）
#place(top + left, dx: 0.6cm, dy: 0.6cm)[
  #rect(fill: white, stroke: light + 4pt, inset: (x: 24pt, y: 12pt))[
    #text(40pt, weight: "bold")[29]
  ]
]
#v(15pt, weak: true)

// ───────────── 部品 ─────────────
#let section_box(title, width, height, content) = {
  v(45pt, weak: true)
  block(
    width: width, height: height, stroke: light + 4pt,
    inset: (top: 62pt, left: 26pt, right: 26pt, bottom: 26pt),
  )[
    #place(top + left, dx: -6pt, dy: -100pt)[
      #rect(stroke: light + 4pt, fill: white, inset: 15pt)[
        == #text(weight: "bold", size: 28pt)[#title]
      ]
    ]
    #content
  ]
}

// 状態ラベル
#let tag(label) = box(
  stroke: light + 3pt, inset: (x: 10pt, y: 4pt), baseline: 4pt,
)[#text(20pt, weight: "bold")[#label]]
#let done = tag("実装済み")
#let wip = tag("実装中")
#let plan = tag("予定")

// 図の箱
#let node(body, fill: white, w: 100%) = rect(
  width: w, inset: 12pt, fill: fill, stroke: light + 4pt,
)[#align(center + horizon)[#text(24pt)[#body]]]
#let arrow = align(center + horizon)[#text(40pt)[➜]]
#let darrow = align(center)[#text(40pt)[⬇]]

// ───────────── 各セクション ─────────────
#let bg_section = section_box("背景・目的", 100%, auto)[
  #grid(
    columns: (1fr, 1fr),
    gutter: 40pt,
    [
      - 全国の郷土芸能（神楽，鹿踊，剣舞など）で伝承が途絶える例の増加
        - 原因：少子高齢化・過疎化による担い手不足，災害・感染症による公演中止
      - 継承の中心は口伝・実演 ➜ 担い手が一度いなくなると再現困難
      - 既存の記録：鑑賞用の映像・文章が中心 @tobunken2016mukei ➜ 囃子の各楽器の演奏内容，由来や継承の歴史，所作の意味は残りにくい
      - モーションキャプチャーやVRによる記録・学習支援の研究 @tamamoto2020kurokawa @yokoyama2025vr：研究者主導の収録が中心 ➜ 地域の人が自ら記録を続けられる仕組み @odashima2013community は少数
    ],
    [
      - 目的：断絶しても後から復活できる形での郷土芸能の保存
      - 試作：保存会や地域の人が投稿・確認に参加できるWeb基盤
      - 特徴：*保存会が身近な機材で記録* × *口承・囃子・映像・動作をまとめて保存* × *再現できるかまで検証*
      - 主な機能
        + 伝承情報の取得：フォーム入力とLLMによる聞き取り
        + 音源分離・採譜：録音からの各楽器の分離と楽譜起こし
        + マルチアングル動画：複数視点の動画の統合と視点切り替え
        + 小物の3D化・動作記録：フォトグラメトリとmocopiによる記録
    ],
  )
]

#let system_section = section_box("システム構成", 100%, auto)[
  - 提供された情報・録音・動画 ➜ サーバー上のワーカーで自動処理
  - 公開対象：*保存会が確認・修正した版のみ*

  #v(4pt)
  #grid(
    columns: (1fr, 50pt, 1.15fr, 50pt, 1fr),
    row-gutter: 12pt,
    align: horizon,
    node(fill: light)[伝承の内容\ （語り・文書）], arrow,
    node[*聞き取り・文字起こし*\ interview-worker], arrow,
    node(fill: light)[伝承記録\ （構造化テキスト）],

    node(fill: light)[演奏の録音], arrow,
    node[*音源分離・採譜*\ audio-worker (GPU)], arrow,
    node(fill: light)[6パート音源\ 囃子譜・MIDI],

    node(fill: light)[複数視点の動画\ （スマートフォン）], arrow,
    node[*同期・変換*\ multiview-worker (GPU)], arrow,
    node(fill: light)[視点切り替え\ 動画],
  )
  #v(4pt)
  #grid(columns: (1fr), darrow)
  #v(4pt)
  #node(fill: light)[
    保存会による確認・修正（版管理） ➜ 管理者承認 ➜ 公開ページ
  ]
]

#let info_section = section_box([機能1：伝承情報の取得　#done], 100%, auto)[
  - 対象8項目：由来・系譜・時期と場所・所作・歌詞・囃子・#box[衣装と道具]・その他
  - *フォーム入力・公開反映*：説明の投稿，保存会確認後の公開ページ表示，スマートフォン対応
  - *LLM聞き取り*：Web画面で同意記録・録音・文字起こし・進捗管理，ローカルLLMによる質問生成と項目別下書き化 @hasegawa2025interview
  - *根拠の保持・検証*：出典・不確か表記・数値警告を保持 ➜ 架空の伝承者の15発言で試験し，発言にない内容の混入0件（質問生成 平均3.6秒）
]

#let audio_section = section_box([機能2：音源分離・採譜　#wip], 100%, 1fr)[
  - 囃子の構成：多くの演目で*唄・掛け声・笛・太鼓・手平鉦・その他*の6パート
  - 録音から各パートを抽出 ➜ ソロ再生と打点・旋律の書き起こし

  #figure(
    gap: 12pt,
    table(
      columns: (auto, 1fr, 1fr),
      align: horizon + center,
      inset: 8pt,
      table.header([パート], [分離], [書き起こし]),
      [唄], [声の分離\ (BS-RoFormer系)], [旋律 (MIDI)],
      [掛け声], [声を唄と短い発声に分割], [発声の時刻],
      [笛], [木管モデルで分離], [旋律（数字譜は予定）],
      [太鼓], table.cell(rowspan: 2)[打楽器を分離し，\ 太鼓と金属音に分割], [打点（打ち方は予定）],
      [手平鉦], [打点],
      [その他], [残り（観客・風・足音）], [—],
    ),
    caption: [6パートの分離と書き起こしの方針],
  )

  - 段階的な分離：「残り」から次のパートを順に取り出す方式
  - 取りこぼしの確認：全パートの和と原音の誤差が −60 dB 以下
  - 拍：beat_thisで推定（小節は予定）．保存会が修正できる下書き

  *現状*
  - 二子鬼剣舞で6パート分離・打点と拍の抽出・MIDI化を確認
  - 定量評価（SI-SDR，打点のF値）：保存会に依頼中の楽器ごとの単独録音で実施
  - 楽譜の表記（口唱歌・篠笛の数字譜）：団体ごとに異なる ➜ 保存会から実例を集めて表示を調整
]

#let multiview_section = section_box([機能3：マルチアングル動画　#done], 100%, auto)[
  - 複数のスマートフォンで撮った各視点の動画をアップロード ➜ 音声をもとに自動で時刻合わせ @kennedy2009lesstalk ➜ 再生中に視点を切り替えられる動画を生成
  - 正面からでは分からない足の運びなども記録可能
  - 4DGSによる自由視点化も試行（8台）➜ 手足やカメラ間の視点が大きく崩れる ➜ 撮った映像をそのまま切り替える方式を採用

  #align(center)[
    #figure(
      caption: [視点切り替えプレイヤー（下段の小窓で視点を選ぶ）],
    )[
      #image("assets/multiview_player.png", width: 32%)
    ]
  ]

  *同期の方法*
  - 帯域ごとの対数エネルギー（10 ms刻み）の相互相関でずれを算出 ➜ 区間ごとに測り直し，ずれと時計の速さの差（ドリフト）を推定
  - 開始時刻の差と音声のずれが5秒超異なるペアは別の回として除外
  - 残りを重み付き最小二乗で統合 ➜ 同じ回の動画ごとにまとめる

  #figure(
    gap: 16pt,
    table(
      columns: (1fr, auto),
      align: horizon + center,
      inset: 10pt,
      table.header([項目], [結果]),
      [演目の振り分け（24本）], [3演目×8本に正しく分類],
      [全体の解との最大残差], [2.5〜15.7 ms（1コマ 33 ms）],
      [同期の処理時間（24本）], [約5秒],
      [視点切り替え後の映像と音声のずれ], [14 ms 以内],
    ),
    caption: [試験撮影（iPhone 8台×3演目）での結果],
  )
]

#let capture_section = section_box([機能4：小物の3Dモデル・モーションキャプチャー　#plan], 100%, auto)[
  - *小物の3Dモデル*：扇子や刀をフォトグラメトリで3D化 ➜ Web上の3Dビューアで閲覧（ビューア基盤は実装済み）
  - *モーションキャプチャー*：演者にmocopiを付けて所作を記録
]

#let plan_section = section_box("今後の予定：復活できるかの検証", 100%, auto)[

  #grid(
    columns: (1fr, 1fr),
    gutter: 24pt,
    node(fill: light)[
      *検証1：実際に保存を行う*\
      #align(left)[12月に萩荘小学校の鶏舞で撮影や録音等を実施 ➜ 必要な情報を保存できるか検証]
    ],
    node(fill: light)[
      *検証2：アーカイブからの復元*\
      #align(left)[演目を知らない人がアーカイブだけで演目の一部を習得 ➜ mocopiの動作記録と保存会の評価で再現度を測定]
    ],
  )
  #v(12pt)
  - 断絶を想定し，記録から復活できるかを確認 ➜ 記録すべき情報と各機能の有効性の解明
]

#let ref_section = section_box("参考文献", 100%, 1fr)[
  #set text(18pt, lang: "en")
  #set par(leading: 0.5em, spacing: 0.6em)
  #bibliography("ref.bib", title: none, style: "ieee")
]

// ───────────── 配置 ─────────────
#bg_section

#block(height: 1fr, grid(
  columns: (50% - 28pt, 50%),
  rows: (100%,),
  gutter: 28pt,
  [
    #block(height: 100%)[
      #system_section
      #info_section
      #audio_section
    ]
  ],
  [
    #block(height: 100%)[
      #multiview_section
      #capture_section
      #plan_section
      #ref_section
    ]
  ],
))
