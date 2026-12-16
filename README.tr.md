# Claude Orchestrator

[English](README.md) · **Türkçe**

> Tek beyin, çok ajan.

[Claude Code](https://claude.com/claude-code) için çok ajanlı bir orkestratör. Oturumu hangi modelle başlattıysan o model **beyin** olur. Beyin işi planlar, her alt görevi doğru ajana, modele ve efor seviyesine yönlendirir, birbirinden bağımsız işleri paralel yürütür, her iddiayı kanıtla doğrular ve sana rapor verir. Planı sen onaylarsın; işi ajanlar yapar.

Alandan bağımsızdır (kodlama, araştırma, yazım, analiz) ve projeden bağımsızdır. `fleet` adlı küçük bir adaptör beceri sayesinde **Claude dışındaki modelleri** de çalıştırabilir: opencode'un ücretsiz modelleri, OpenCode Go ve codex.

---

## Neden bir orkestratör daha?

Çoğu orkestratör her işi bir ajan sürüsüne atar. Bu proje birkaç ilke üzerine kurulu:

1. **Önce triage.** Önemsiz iş inline yapılır: plan da ajan da yok. Küçük iş 5 maddelik hafif bir plan alır. Tam tören yalnızca gerçekten büyük ya da riskli işler içindir.
2. **Beyin yönetir, ajanlar üretir.** Orkestratör kendi context'ini planlama ve karar için temiz tutar.
3. **Onay plandan sonra gelir.** Değişiklik gerektiren bir işte ilk istek asla onay sayılmaz. Hangi görevin hangi modelle çalışacağını ve ne kadara mal olacağını da içeren planı görürsün, sonra evet dersin.
4. **İddia değil kanıt.** Bir ajanın "bitti" demesi hiçbir şey kanıtlamaz. Raporlarda test çıktısı, diff, dosya yolu ya da kaynak bulunmak zorunda. Büyük işlerde sonucu **bağımsız bir doğrulayıcı** kontrol eder.
5. **Her dosyaya tek yazar.** Paralel çalışan yazarlar izole git worktree'lerinde çalışır; birbirine bağımlı görevler arasında sözleşmeler açıkça aktarılır.
6. **Devre kesici.** Aynı görevde iki başarısız denemeden sonra orkestratör döngüye girmez; durur ve teşhisle birlikte sana eskale eder.
7. **Küçük çekirdek, gerektiğinde oyun kitapları.** Çekirdek beceri yaklaşık 130 satır. Alana özgü oyun kitapları yalnızca iş gerektirdiğinde yüklenir.

## İçinde neler var

```
skills/
  orchestrator/                 beyin (/orchestrator ile çağrılır)
    SKILL.md                    triage → plan → dağıtım → doğrulama → rapor
    references/
      coding.md                 git ön kontrolü, worktree, sözleşmeler, doğrulama listesi
      research.md               alt sorular, kaynak gösterme, çapraz doğrulama
      writing.md                outline → taslak → eleştiri → revizyon
      brief-template.md         her ajana giden görev şablonu
      report-contract.md        her ajanın döndürmek zorunda olduğu rapor
  fleet/                        harici model CLI'leri için adaptör
    SKILL.md
    scripts/run-worker.sh       tek arayüz: list / run
agents/
  scout.md        haiku · low      hızlı, salt okunur keşif
  architect.md    opus · high      tasarım, sözleşmeler, ödünleşimler (salt okunur)
  builder.md      sonnet · medium  yalnızca sahibi olduğu dosyalarda uygular
  verifier.md     opus · high      bağımsız doğrulama, asla düzeltmez
  researcher.md   sonnet · medium  kaynaklı web araştırması (salt okunur)
  fleet-worker.md haiku · low      harici modeli çalıştırır, iddialarını doğrular
install.sh
```

## Kurulum

```bash
git clone https://github.com/ArdaNogay/claude-orchestrator.git
cd claude-orchestrator
./install.sh
```

Seçenekler:

| Bayrak | Etkisi |
|---|---|
| *(yok)* | `~/.claude` içine kopyalar; zaten var olan dosyaları atlar |
| `--link` | Kopyalamak yerine sembolik bağlantı kurar; `git pull` kurulumu da günceller |
| `--force` | Var olan dosyaları değiştirir. Eskileri `*.bak-<zaman>` olarak saklanır |
| `--dry-run` | Hiçbir şeyi değiştirmeden ne yapılacağını gösterir |
| `--uninstall` | Bu reponun kurduklarını kaldırır |

Ardından yeni ajanların tanınması için **yeni bir Claude Code oturumu başlat**.

## Kullanım

```
/orchestrator Raporlar sayfasına testleriyle birlikte CSV dışa aktarma ekle
```

Beyin işi sınıflandırır, gerektiğinde paralel olarak araştırır ve şuna benzer bir plan sunar:

| Görev | Ajan | Model · efor | Maliyet | Sahip olduğu dosyalar | Bağımlılık |
|---|---|---|---|---|---|
| Rapor kodunu ve mevcut dışa aktarımları çıkar | scout | haiku · low | ücretli, düşük | yok | — |
| CSV serileştirici + uç noktayı uygula | builder | sonnet · medium | ücretli | `src/export/*` | 1 |
| Bağımsız doğrulama | verifier | opus · high | ücretli | yok | 2 |

Planı bir kez onaylarsın; bu onay modelleri de kapsar. Beyin ardından planı dalgalar halinde yürütür, sonucu doğrular ve rapor verir. Sen açıkça istemedikçe asla commit atmaz, push'lamaz, merge etmez ya da yayınlamaz.

### Modelleri kendin seçmek

Hiçbir şey belirtmezsen beyin her görev için zorluğa göre bir model ve efor önerir. İstersen bunu tüm görevler için ya da yalnızca bazıları için ezebilirsin:

```
/orchestrator Auth modülünü refactor et model=opus effort=high
/orchestrator utils için birim testleri yaz, builder'larda opencode/deepseek-v4.1-flash-free kullan
```

Beyin adını verdiğin modelin gerçekten var olduğunu kontrol eder. Onu asla sessizce başka bir modelle değiştirmez.

### Sadece kod değil

```
/orchestrator 10M dokümanlık bir RAG sistemi için en iyi 4 vektör veritabanını karşılaştır
/orchestrator Yeni backend geliştiricileri için 2 sayfalık bir oryantasyon rehberi yaz
```

Araştırma işlerinde her iddianın bir kaynağı olmak zorunda; kilit iddialar ayrıca çapraz doğrulanır. Yazım işleri şu sırayla ilerler: outline → onay → taslak → bağımsız eleştiri → revizyon.

## Harici modeller (`fleet`)

`fleet`, beynin ya da doğrudan senin bir görevi başka bir modelin CLI'sinde çalıştırmanı sağlar:

```
fleet'in kullanabileceği modelleri listele
Migration betiğini codex'e yazdır, önce salt okunur
Bu refactor'ü ücretsiz bir opencode modeliyle dene
```

| Sağlayıcı | Maliyet katmanı | Sandbox |
|---|---|---|
| opencode ücretsiz modeller (`opencode/*-free`) | ücretsiz | yok: okuma modunu yalnızca prompt sağlar |
| OpenCode Go (`opencode-go/*`) | abonelik | yok: okuma modunu yalnızca prompt sağlar |
| codex | abonelik veya ücretli | gerçek (`read-only` / `workspace-write`) |

Planlama ve son doğrulama her zaman Claude tarafında kalır. Harici modeller işçidir; son sözü doğrulayıcı söyler. Maliyeti bilinmeyen her model **ücretli** sayılır ve kullanılmadan önce bildirilir.

## Güvenlik garantileri

- Sen açıkça istemedikçe dallarına commit atılmaz; push, merge, PR, yayın ya da silme yapılmaz
- Commit'lenmemiş değişikliklerin asla stash'lenmez, sıfırlanmaz ya da üzerine yazılmaz
- Çalışmamış bir test asla geçti diye raporlanmaz; her kontrol şu etiketlerden birini alır: Passed / Failed / Not executed / Not applicable / Blocked
- Uygulayan ajanın kendi yaptığı doğrulama **bağımsız değil** diye etiketlenir
- Geçici dosyalar son raporda listelenir; senin onayın olmadan hiçbir şey silinmez
- Harici CLI'ler asla sandbox'sız bayraklarla çalıştırılmaz; opencode yalnızca izole bir worktree içinde yazma yetkisi alır

## Gereksinimler

- Güncel bir Claude Code sürümü (subagent'lar, beceri sistemi ve worktree izolasyonu gerekiyor)
- Kodlama oyun kitabının izolasyon özellikleri için `git`
- İsteğe bağlı: `fleet` için [opencode](https://opencode.ai) ve/veya [codex](https://github.com/openai/codex) CLI'leri
- macOS veya Linux (bash, perl)

## Projeye özel bilgi

Orkestratör, projelerin hakkında bilerek hiçbir şey bilmez. Projeye özel kuralları (portlar, deploy akışı, kısıtlar, yaşanarak öğrenilmiş dersler) her projenin kendi `CLAUDE.md` dosyasına yaz. Claude Code bu dosyayı otomatik yükler; böylece orkestratör o kuralları kendisi taşımadan miras alır.

## Durum

Bu genç bir proje. Neyin doğrulandığı tam olarak şöyle:

- ✅ Tüm dosyaların frontmatter'ı geçerli YAML olarak ayrıştırılıyor
- ✅ `fleet` uçtan uca duman testi: okuma modundaki ücretsiz bir opencode modeli beklenen çıktıyı döndürdü ve hiçbir dosyayı değiştirmedi
- ✅ Adaptörün zaman aşımı mekanizması çalışıyor (çıkış kodu 142)
- ⏳ Henüz denenmedi: codex adaptörü (`codex exec --help` çıktısına göre yazıldı), opencode yazma modu ve büyük paralel worktree çalıştırmaları

Geri bildirim ve issue'lar memnuniyetle karşılanır. Bir çalıştırma ters giderse paylaşılabilecek en faydalı iki şey orkestratörün son raporu ve `.orchestrator/<görev>/state.md` dosyasıdır.
