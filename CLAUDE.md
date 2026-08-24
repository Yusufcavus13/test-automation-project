# Proje Kurallari (Claude icin baglayici)

## Kalite kapisi

Bu projede **tek dogrulama komutu** vardir:

```
./scripts/verify.sh          # hizli kapi
./scripts/verify.sh deep     # + yavas (e2e) testler
./scripts/verify.sh fix      # once formati duzelt, sonra kapi
```

CI de tam olarak bu komutu calistirir. Adimlari elle tek tek kosturma,
kapiyi calistir.

## Degistirilemez kurallar

1. **Kapi kirmizi ise is bitmemistir.** Yesillenene kadar duzeltmeye devam et.
2. **Testi hatayi gizlemek icin degistirme.** Test kirmizi ise once *kaynak
   kodu* supheli kabul et. Testin kendisi yanlissa duzeltme yapmadan once
   kullaniciya soyle ve onay al.
3. **`main` dalina dogrudan commit/push yok.** Yeni dal ac, PR ac.
   Birlestirme kararini kullanici verir.
4. **`git push --force` yasak.** Gecmisi silme, yeni commit at.
   3. ve 4. maddeyi `.git/hooks/pre-push` zorlar; kurmak icin
   `./scripts/install-git-hooks.sh`. Bu kanca komut metnine degil gercek
   push olayina baktigi icin yanlis alarm vermez ve kullanicinin kendi
   terminalindeki push'lari da kapsar.
5. **Sir/anahtar/parola koda yazilmaz.** Ortam degiskeni veya GitHub Secrets kullan.
6. **Kapsam (coverage) tabanini dusurme.** Yeni kod yaziyorsan testini de yaz.

## Test katmanlari

| Katman | Etiket | Ne zaman kosar | Sure |
|---|---|---|---|
| Hizli | (etiketsiz) | her kaydetme, her push | saniyeler |
| Yavas | `@Tag("e2e")` | sadece PR / `deep` modu | dakikalar |

Aga cikan, tarayici acan, cihaz gerektiren her test `@Tag("e2e")` almalidir.

## Projeye ozel kontroller

`scripts/checks/` altindaki her calistirilabilir `.sh` dosyasi kapinin
parcasidir. Yeni bir proje kurali koymak istiyorsan oraya bir script ekle —
hatirlanmasi gereken bir kural degil, makinenin zorladigi bir kural olsun.

## Yeni dil / yeni proje

Proje tipi `scripts/verify.sh` tarafindan otomatik taninir. Desteklenmeyen bir
dil eklemek icin `scripts/adapters/<isim>.sh` yaz ve su fonksiyonlari tanimla:

```
step_setup  step_fmt  step_fmt_check  step_lint  step_build  step_test  step_e2e
```

Baska hicbir yeri degistirmen gerekmez.
