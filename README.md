# Otomatik Kalite Kapisi

Kodun kendi kendini kontrol ettigi, hatali kodun GitHub'a girmesini engelleyen
bir sistem. Dilden bagimsiz calisir.

## Kurulum (depoyu her klonladiginda bir kez)

```bash
./scripts/install-git-hooks.sh
```

Bu, git'in `pre-push` kancasini kurar: korunan dala dogrudan push'u ve
gecmisi ezen push'u engeller, ayrica push oncesi kapiyi kosar.

## Tek komut

```bash
./scripts/verify.sh
```

Ciktisi ya `KAPI ACIK` ya da `KAPI KAPALI` olur. Baska bir sey ezberlemene
gerek yok.

| Komut | Ne yapar |
|---|---|
| `./scripts/verify.sh` | Hizli kapi: format, lint, derleme, hizli testler, sir taramasi |
| `./scripts/verify.sh fix` | Once formati otomatik duzeltir, sonra kapiyi kosar |
| `./scripts/verify.sh deep` | Hizli kapi + yavas tarayici (e2e) testleri |
| `./scripts/verify.sh setup` | Bagimliliklari kurar |

## Nasil calisiyor

```
Claude kod yazar
   |
   +-- [hook] her kaydetmede format otomatik duzelir
   |
   +-- [hook] "bitti" demeye kalkinca TAM kapi kosar
   |          kirmizi ise BITIREMEZ, duzeltmeye devam eder
   |
   +-- [git]  push etmeye kalkinca kapi + main korumasi
   |
   +-- [CI]   GitHub'da ayni komut tekrar kosar
   |
   +-- PR acilir -> birlestirme karari SENDE
```

Hook'lar `.claude/settings.json` icinde tanimli, scriptleri `scripts/hooks/`
altinda. Bu kontroller Claude'un hatirlamasina bagli degil; makine zorluyor.

## Dosya duzeni

```
scripts/
  verify.sh            <- ana kapi (dili otomatik tanir)
  adapters/            <- her dil icin bir dosya
    java-maven.sh  gradle.sh  node.sh  python.sh  flutter.sh  go.sh
  checks/              <- projeye ozel kurallar
    playwright-surum-uyumu.sh
  hooks/               <- Claude Code kancalari
    post-edit.sh  stop-gate.sh
  git-hooks/           <- git'in kendi kancalari
    pre-push
  install-git-hooks.sh <- kancalari .git/hooks/ altina kurar
.claude/settings.json  <- kancalarin baglandigi yer
CLAUDE.md              <- Claude'un uymak zorunda oldugu kurallar
```

## Baska bir projeye tasima

1. `scripts/`, `.claude/settings.json` ve `CLAUDE.md` dosyalarini kopyala.
2. `./scripts/install-git-hooks.sh` calistir.
3. `./scripts/verify.sh` calistir — proje tipini kendi bulur.
3. Tanimadiysa `scripts/adapters/` altina bir dosya ekle, 7 fonksiyon yaz.

Desteklenen: Java/Maven, Gradle (Android dahil), Node/TypeScript, Python,
Flutter/Dart, Go.

## Test katmanlari

Yavas testler (aga cikan, tarayici acan) `@Tag("e2e")` ile isaretlenir ve
gunluk calismada atlanir. Sadece PR'da ve `deep` modunda kosarlar. Boylece
Claude'un duzeltme dongusu saniyeler surer, dakikalar degil.
