<div align="center">

<p><a href="README.md"><img src="https://img.shields.io/badge/%F0%9F%87%AC%F0%9F%87%A7%20English-161B22?style=for-the-badge&labelColor=07132D" alt="English"></a> <a href="README.es.md"><img src="https://img.shields.io/badge/%F0%9F%87%AA%F0%9F%87%B8%20Espa%C3%B1ol-161B22?style=for-the-badge&labelColor=07132D" alt="Español"></a> <a href="README.de.md"><img src="https://img.shields.io/badge/%F0%9F%87%A9%F0%9F%87%AA%20Deutsch-161B22?style=for-the-badge&labelColor=07132D" alt="Deutsch"></a> <a href="README.pt.md"><img src="https://img.shields.io/badge/%F0%9F%87%B5%F0%9F%87%B9%20Portugu%C3%AAs-161B22?style=for-the-badge&labelColor=07132D" alt="Português"></a> <a href="README.zh.md"><img src="https://img.shields.io/badge/%F0%9F%87%A8%F0%9F%87%B3%20%E4%B8%AD%E6%96%87-00D9FF?style=for-the-badge&labelColor=07132D" alt="中文"></a> <a href="README.pl.md"><img src="https://img.shields.io/badge/%F0%9F%87%B5%F0%9F%87%B1%20Polski-161B22?style=for-the-badge&labelColor=07132D" alt="Polski"></a> <a href="README.ru.md"><img src="https://img.shields.io/badge/%F0%9F%87%B7%F0%9F%87%BA%20%D0%A0%D1%83%D1%81%D1%81%D0%BA%D0%B8%D0%B9-161B22?style=for-the-badge&labelColor=07132D" alt="Русский"></a></p>

<img src="docs/assets/ui/hero-zh.svg" alt="CARBONUXIS" width="100%">
<!-- contador:inicio -->
<p align="center"><img src="https://komarev.com/ghpvc/?username=MAXIMILIANOGROSS-carbonuxis-ios&label=%F0%9F%91%81%20%E8%AE%BF%E9%97%AE%E9%87%8F&color=00d4ff&style=for-the-badge" alt="访问量"></p>
<!-- contador:fin -->

<a href="#a-what"><img src="docs/assets/ui/nav-zh-what.svg" alt="简介" height="44"></a> <a href="#a-feat"><img src="docs/assets/ui/nav-zh-feat.svg" alt="功能" height="44"></a> <a href="#a-how"><img src="docs/assets/ui/nav-zh-how.svg" alt="工作原理" height="44"></a> <a href="#a-gal"><img src="docs/assets/ui/nav-zh-gal.svg" alt="图库" height="44"></a> <a href="#a-stack"><img src="docs/assets/ui/nav-zh-stack.svg" alt="技术栈" height="44"></a> <a href="#a-lic"><img src="docs/assets/ui/nav-zh-lic.svg" alt="许可" height="44"></a>

<h3>Carbonuxis 是 ENODEUS 套件的第二款应用：碳足迹、水足迹与废弃物足迹追踪——天生可验证。</h3>

<a href="https://enodeus.ch"><img src="https://img.shields.io/badge/%E5%AE%98%E7%BD%91-enodeus.ch-FFB52E?style=for-the-badge&labelColor=07132D" alt="官网"></a> <a href="https://enodeus.ch/verify.html"><img src="https://img.shields.io/badge/%E9%AA%8C%E8%AF%81%E6%96%87%E6%A1%A3-verify-2BFF88?style=for-the-badge&labelColor=07132D" alt="验证文档"></a> <a href="https://apps.apple.com/de/app/carbonuxis/id6798267042"><img src="https://img.shields.io/badge/App%20Store-App%20Store-0D96F6?style=for-the-badge&labelColor=07132D&logo=apple&logoColor=white" alt="App Store"></a>

<img src="docs/assets/ui/ticker-zh.svg" alt="status" width="100%">
<img src="docs/assets/ui/pulse.svg" alt="" width="100%">

</div>

<a id="a-what"></a>

<img src="docs/assets/ui/section-zh-1.svg" alt="简介" width="100%">

## ✨ 简介

Carbonuxis 把 ENODEUS 仪表盘式的清晰带入可持续发展报告。个人和企业回答引导式问卷，即可得到 **碳足迹**（GHG Protocol，范围 1–3）、**水足迹** 和 **废弃物足迹**，配有数据面板以及可在 ENODEUS 门户上 **验证** 的报告。真实数字，不加修饰。

<img src="docs/assets/ui/stats-zh.svg" alt="stats" width="100%">

<a id="a-feat"></a>

<img src="docs/assets/ui/section-zh-2.svg" alt="功能" width="100%">

## ⚡ 功能

<table>
<tr><td width="50%"><img src="docs/assets/ui/feature-zh-1.svg" width="100%"></td><td width="50%"><img src="docs/assets/ui/feature-zh-2.svg" width="100%"></td></tr>
<tr><td width="50%"><img src="docs/assets/ui/feature-zh-3.svg" width="100%"></td><td width="50%"><img src="docs/assets/ui/feature-zh-4.svg" width="100%"></td></tr>
</table>

<a id="a-how"></a>

<img src="docs/assets/ui/section-zh-3.svg" alt="工作原理" width="100%">

## 🔁 工作原理

<img src="docs/assets/ui/pipeline-zh.svg" alt="pipeline" width="100%">

```mermaid
flowchart LR
  N0["👤 资料"]
  N1["📝 问卷"]
  N2["🧮 计算器"]
  N3["📊 面板"]
  N4["📄 报告"]
  N5["✅ 验证"]
  N0 --> N1 --> N2 --> N3 --> N4 --> N5
  style N0 fill:#0B1B3F,color:#fff,stroke:#00D9FF
  style N1 fill:#0B1B3F,color:#fff,stroke:#873DFF
  style N2 fill:#0B1B3F,color:#fff,stroke:#FFB52E
  style N3 fill:#0B1B3F,color:#fff,stroke:#FF6B47
  style N4 fill:#0B1B3F,color:#fff,stroke:#2BFF88
  style N5 fill:#0B1B3F,color:#fff,stroke:#00D9FF
```

<div align="center"><img src="docs/assets/video.webp" alt="CARBONUXIS" width="100%"></div>

<a id="a-gal"></a>

<img src="docs/assets/ui/section-zh-4.svg" alt="图库" width="100%">

## 📸 图库

<table>
<tr><td width="50%"><img src="docs/assets/carbonuxis-web.jpg" alt="Carbonuxis 产品页面"><br><sub><b>Carbonuxis 产品页面</b></sub></td><td width="50%"><img src="docs/assets/enodeus-verify.jpg" alt="ENODEUS 文档验证门户"><br><sub><b>ENODEUS 文档验证门户</b></sub></td></tr>
<tr><td width="50%"><img src="docs/assets/appstore.jpg" alt="我在 App Store 上的应用"><br><sub><b>我在 App Store 上的应用</b></sub></td></tr>
</table>

<a id="a-stack"></a>

<img src="docs/assets/ui/section-zh-5.svg" alt="技术栈" width="100%">

## 🛠️ 技术栈

<p align="center">
<img src="https://img.shields.io/badge/Swift-5-F05138?style=for-the-badge&labelColor=07132D&logo=swift&logoColor=white" alt="Swift">
<img src="https://img.shields.io/badge/SwiftUI-iOS-0D96F6?style=for-the-badge&labelColor=07132D&logo=swift&logoColor=white" alt="SwiftUI">
<img src="https://img.shields.io/badge/Firebase-Auth-FFCA28?style=for-the-badge&labelColor=07132D&logo=firebase&logoColor=white" alt="Firebase">
<img src="https://img.shields.io/badge/GHG%20Protocol-Scope%201%20%C2%B7%202%20%C2%B7%203-2BFF88?style=for-the-badge&labelColor=07132D" alt="GHG Protocol">
<img src="https://img.shields.io/badge/PDF-verifiable%20report-D52B1E?style=for-the-badge&labelColor=07132D" alt="PDF">
</p>

<img src="docs/assets/ui/section-zh-6.svg" alt="快速开始" width="100%">

## 🚀 快速开始

```bash
open CARBONUXIS/CARBONUXIS.xcodeproj
```

1. 打开 <code>CARBONUXIS/</code> 中的 Xcode 项目。
2. 添加你的 Firebase 配置。
3. 选择模拟器或 iPhone 并按 Cmd + R。
4. 创建个人或企业档案并回答问卷。

<img src="docs/assets/ui/section-zh-7.svg" alt="链接" width="100%">

## 🔗 链接

- [官网](https://enodeus.ch)
- [验证文档](https://enodeus.ch/verify.html)
- [App Store](https://apps.apple.com/de/app/carbonuxis/id6798267042)

<a id="a-lic"></a>

<img src="docs/assets/ui/section-zh-8.svg" alt="许可" width="100%">

## 📜 许可

[Maximiliano Olmos Sánchez](https://www.linkedin.com/in/maximiliano-olmos-sanchez/) 为 ENODEUS 开发的专有软件。**保留所有权利。** 如需授权或合作，请联系 **hola@islandcrew.es**。

> 🔒 本仓库的源代码为私有。

<img src="docs/assets/ui/pulse.svg" alt="" width="100%">

<div align="center">

<img src="docs/assets/carbonuxis-icon.png" width="110" alt="CARBONUXIS">

作者 **[Maximiliano Olmos Sánchez](https://www.linkedin.com/in/maximiliano-olmos-sanchez/)** · ENODEUS<br>
**hola@islandcrew.es** · <b>产自加那利群岛 🌴</b>

</div>
