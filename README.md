![Pokemon Game](https://raw.githubusercontent.com/Celtors/storage/main/pikachu.jpg)

# POKEMON GAME
> Presented in prolog. 

Project "Pokemon Game" ini adalah tugas besar dari mata kuliah Logika Komputasional IF1221. Game ini direpresentasikan dengan menggunakan bahasa pemrograman Prolog dan dalam proses pembuatannya melibatkan rekursi, implementasi list, Cut, Fail, dan Loop.

## Project Structure

Struktur Direktori dari project ini adalah sebagai berikut.

```shell
C:.
│   README.md
│
├───doc
│       Progress1_G02.pdf
│       Progress2_G02.pdf
|       Laporan_G02.pdf
│
└───src
        battle-ai.pl
        battle-logic.pl
        core-logic.pl
        dynamic-facts.pl
        general-tools.pl
        leveling.pl
        map.pl
        main.pl
        planing-file.pl
        skill-logic.pl
        start-game.pl
        static-facts.pl
        ui.pl
```

## Getting started

Untuk menggunakan program ini Anda perlu meng-install GNU Prolog Compiler dahulu pada tautan ini.

```
(http://www.gprolog.org/#download)
```

Silahkan download binary distribution yang sesuai dengan spesifikasi komputer/laptop Anda.

Setelah itu buka GNU Compiler kemudian jalankan perintah berikut.

```shell

| ?- consult('direktori main.pl').
| ?- startGame.

```
## The Game Flow

1. Permainan dimulai dengan tahap inisialisasi startGame: pemain memasukkan nama, memilih dua Pokemon common level 1 sebagai starter, dan sistem akan secara acak membuat map berukuran 8x8 beserta penempatan Pokemon dan elemen lainnya
Pada saat  pemain bermain, permain dapat melakukan:
Ketika pemain berjalan di map, pemain dapat menampilkan info, bergerak, dan berinteraksi dengan monster liar jika bertemu Pokémon.

2. Ketika pemain sedang berada dalam pertarungan dengan Pokémon liar, pemain dapat memerintahkan Pokémon-nya untuk melakukan attack, defend, atau menggunakan skill. Pemain juga dapat menukar Pokémon-nya di awal pertarungan. Jika pemain berhasil mengalahkan Pokémon liar, pemain bisa memilih untuk mengambil Pokémon tersebut atau tidak.
Setiap Pokémon memiliki rarity, type, dan skill yang berbeda. Setiap Pokémon juga dapat berevolusi pada level tertentu.

3. Pemain dapat bertarung dengan Pokémon liar untuk meningkatkan level Pokémon dalam deck-nya. Pokemon yang mati bisa mendapatkan heal.

4. Permainan akan berakhir ketika pemain sudah bergerak 20 move dan berhasil mengalahkan atau dikalahkan final boss. Setelah menempuh 20 move, pemain akan melawan Pokémon legendaris, pemain dinyatakan berhasil memenangkan permain ketika berhasil mengalahkan Pokémon legendaris (perkuat Pokémon di deck sebelum melawan Pokémon legendaris). Program akan secara otomatis menjalankan end game.

## Game Command and Control

Berikut adalah beberapa perintah yang digunakan selama permainan di dalam game.

* ### startGame.

Command startGame. digunakan untuk memulai permainan Pokémon.

Contoh penggunaan:

```shell

| ?- startGame.

```

* ### move(Direction).
Command move(Direction). digunakan untuk menggerakkan pemain satu petak dalam arah tertentu di peta.

Contoh penggunaan:

```shell

| ?- move(up). % untuk bergerak ke atas pada peta.

```

* ### showMap.
Command showMap. digunakan untuk menampilkan kondisi peta permainan terkini, termasuk posisi pemain, petak rumput, Pokémon liar common, dan sisa jumlah langkah (turn).

Contoh penggunaan:

```shell

| ?- showMap.

```

* ### daftar.
Command daftar. menampilkan seluruh daftar command yang tersedia dalam permainan beserta penjelasan singkatnya.

Contoh penggunaan:

```shell

| ?- daftar.

```

* ### 1.
Command 1. untuk memilih opsi bertarung setelah bertemu pokemon pada map. 

Contoh penggunaan:

```shell

| ?- 1.

```

* ### 2.
Command 2. untuk memilih opsi menangkap setelah bertemu pokemon pada map. 
Pada saat menangkap, terdapat aturan catch rate untuk keberhasilan. Jika hasil catch ratenya > 50, pemain bisa mendapatkan pokemon tersebut secara langsung, sebaliknya, jika  hasil catch ratenya <= 50, pemain WAJIB bertarung dengan pokemon tersebut.

Contoh penggunaan:

```shell

| ?- 2.

```

* ### 3.
Command 3. untuk memilih opsi kabur setelah bertemu pokemon pada map.

Contoh penggunaan:

```shell

| ?- 3.

```

* ### attack.
Command attack. digunakan untuk melakukan serangan fisik standar(ATK) dari monster aktif pemain ke monster lawa*n dengan damage yang telah ditentukan.

Contoh penggunaan:

```shell

| ?- attack.

```

* ### defend.
Command defend. digunakan untuk meningkatkan pertahanan monster selama 1 serangan dengan mengurangi dampak serangan sebesar 30%.

Contoh penggunaan:

```shell

| ?- defend.

```

* ### skill(SkillSlot)
Command skill(SkillSlot). digunakan untuk Pokémon milik pemain menggunakan salah satu skill yang dimilikinya berdasarkan urutan di daftar skill (SkillSlot = 1, 2, dst).

Contoh penggunaan:

```shell

| ?- skill(1). % untuk menggunakan skill 1 pokemon.

```

* ### showBag.
Command showBag digunakan untuk melihat item yang telah didapatkan atau pokemon liar yang telah ditangkap selama permainan

Contoh penggunaan:

```shell

| ?- showBag.

```

* ### showParty.
Command showParty digunakan untuk melihat 4 pokemon yang akan digunakan pemain untuk bertarung dengan pokemon liar selama permainan. Party ini dapat diganti dengan command setParty(P, I).

Contoh penggunaan:

```shell

| ?- showParty.

```
Perintah-perintah lainnya dapat dilihat pada Laporan Tugas Besar, ataupun melalui perintah "daftar.".

## Contributors

|No.|Nama|NIM|
|:-:|:--|:-:|
|1|Benedict Darel Setiawan|13524057| 
|2|Marcel Luther Sitorus|13524063| 
|3|Mikhael Benereal Tampubolon|13524009| 
|4|Kalyca Nathania Benedicta Manullang|13524071| 

## Links

Berikut link pengerjaan tugas besar.

- Repository: https://github.com/GAIB22/praktikum-if1221-logika-komputasional-kalah-cepat.git

