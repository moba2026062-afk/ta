\# ==============================================================================

\# TradeAssistant Framework Specification

\# ==============================================================================

\#

\# Document : EVENT\_SYSTEM\_SPEC.md

\# Project  : TradeAssistant Framework

\# Version  : 1.11 (RECONCILED, ARCHITECTURE LOCK)

\# Status   : ARCHITECTURE LOCK

\#

\# Depends On :

\#     FRAMEWORK\_SPEC.md

\#     DATA\_CONTRACT\_SPEC.md

\#

\# ------------------------------------------------------------------------------

\# RECONCILIATION NOTE (v1.0 -> v1.1)

\# ------------------------------------------------------------------------------

\# Direview penuh terhadap seluruh dokumen ARCHITECTURE LOCK lain yang

\# bergantung pada dokumen ini (API\_GUIDELINE, CODING\_STANDARD, DATA\_

\# CONTRACT\_SPEC, ERROR\_HANDLING\_SPEC). Tidak ditemukan konflik struktural.

\#

\# Satu celah kecil diperbaiki: Section 12 (EVENT DATA) mensyaratkan Payload

\# menggunakan Data Contract, tetapi DATA\_CONTRACT\_SPEC.md sebelumnya tidak

\# tercantum di Depends On. Ditambahkan agar graph dependency dokumen akurat.

\#

\# Status dinaikkan dari DRAFT menjadi ARCHITECTURE LOCK.

\#

\# ------------------------------------------------------------------------------

\# RECONCILIATION NOTE (v1.1 -> v1.2) — Sesi 4, audit OBJECT\_REGISTRY\_SPEC.md

\# ------------------------------------------------------------------------------

\# Perubahan ADDITIVE ONLY, tidak ada Event lama yang diubah/dihapus.

\#

\# Section 7 (EVENT TYPES): kategori baru "Object Event" ditambahkan

\# (EVT\_OBJECT\_REGISTERED/REMOVED/DESTROYED/SELECTED/UNSELECTED/LOCKED/

\# UNLOCKED/VISIBLE/HIDDEN) untuk menutup celah T10 (OBJECT\_REGISTRY\_SPEC.md

\# sebelumnya mendefinisikan Event sendiri di luar dokumen ini). Update/Move

\# SENGAJA tidak dijadikan Event Bus event (lihat catatan di Section 7) untuk

\# mencegah Event Bus flooding pada 10.000+ object — keputusan eksplisit

\# User, Sesi 4.

\#

\# ------------------------------------------------------------------------------

\# RECONCILIATION NOTE (v1.2 -> v1.3) — Sesi 5, audit GUI\_FRAMEWORK\_SPEC.md

\# ------------------------------------------------------------------------------

\# Perubahan ADDITIVE ONLY, tidak ada Event lama yang diubah/dihapus.

\#

\# Section 7 (EVENT TYPES), kategori "GUI Event": 6 Event ditambahkan

\# (EVT\_WINDOW\_OPENED, EVT\_WINDOW\_CLOSED, EVT\_TEXT\_CHANGED, EVT\_MENU\_SELECTED,

\# EVT\_FOCUS\_CHANGED, EVT\_SHORTCUT\_TRIGGERED) untuk menutup celah T19

\# (GUI\_FRAMEWORK\_SPEC.md v1.0 sebelumnya mendefinisikan Event sendiri di

\# luar dokumen ini, termasuk penamaan yang tidak konsisten dengan konvensi

\# \_ED/\_D yang sudah dipakai kategori GUI Event: CHANGED/MOVED/RESIZED).

\#

\# Section 7: kategori baru "Theme Event" ditambahkan (EVT\_THEME\_LOADED/

\# CHANGED/APPLIED/IMPORTED/EXPORTED/RESET/UPDATED) — katalog resmi

\# dipindahkan dari THEME\_SYSTEM\_SPEC.md Section 20 (sebelumnya

\# mendefinisikan Event sendiri di luar dokumen ini, rekurensi T10/T19).

\# Theme Service (SERVICE\_CONTAINER\_SPEC.md Section 6, Core Service)

\# adalah publisher resmi — keputusan T20 (Sesi 5): Theme adalah Service

\# resmi, GUI Framework hanya consumer yang subscribe ke Event ini untuk

\# re-apply style ke seluruh Widget.

\#

\# Keputusan User, Sesi 5.

\# ==============================================================================
\# RECONCILIATION NOTE (v1.3 -> v1.4) --- Sesi 8, audit DRAW\_ENGINE\_SPEC.md (T37)
\# ==============================================================================
\# Temuan: DRAW\_ENGINE\_SPEC.md v1.1 (Sesi 7, T31) mengklaim dokumen ini sudah
\# menambah 6 Event ke kategori "Drawing Event" (EVT\_DRAW\_SHOW/HIDE/SELECT/
\# UNSELECT/LAYER\_CHANGE/ANIMATION\_END), tapi perubahan itu TIDAK PERNAH
\# benar-benar dieksekusi di dokumen ini --- versi masih 1.3, kategori
\# "Drawing Event" masih hanya 4 Event lama (CREATE/UPDATE/DELETE/REFRESH).
\#
\# Diperbaiki: Section 7, kategori "Drawing Event" ditambah 6 Event resmi
\# (EVT\_DRAW\_SHOW, EVT\_DRAW\_HIDE, EVT\_DRAW\_SELECT, EVT\_DRAW\_UNSELECT,
\# EVT\_DRAW\_LAYER\_CHANGE, EVT\_DRAW\_ANIMATION\_END), total 10 Event, selaras
\# DRAW\_ENGINE\_SPEC.md Section 19. Perubahan ADDITIVE ONLY, tidak ada Event
\# lama yang diubah/dihapus. Payload tetap mengikuti struktur generik
\# Section 12 (EVENT DATA) + Drawing Contract (DATA\_CONTRACT\_SPEC.md
\# Section 17), tidak perlu Section baru.
\#
\# Keputusan User, Sesi 8.
\# ==============================================================================
\# RECONCILIATION NOTE (v1.4 -> v1.5) --- Sesi 10, audit WORKSPACE\_SPEC.md (W1/W2)
\# ==============================================================================
\# W1: Section 11 (EVENT NAMING) memakai "EVT\_WORKSPACE\_LOADED" sebagai contoh,
\# padahal Section 7 (Workspace Event, katalog resmi) mendaftarkan
\# "EVT\_WORKSPACE\_LOAD" (bentuk dasar, tanpa akhiran -ED) --- inkonsistensi
\# internal dokumen ini sendiri. Diperbaiki: contoh di Section 11 diganti ke
\# EVT\_WORKSPACE\_CREATED (event yang sudah benar-benar terdaftar, past-tense,
\# tidak konflik dengan bentuk dasar LOAD/SAVE).
\#
\# W2: WORKSPACE\_SPEC.md mendefinisikan 7 Event Workspace tambahan (CREATED,
\# RENAMED, DELETED, BACKUP, RESTORED, IMPORTED, EXPORTED) yang belum
\# terdaftar di Section 7. Diperbaiki: ditambahkan additive ke grup
\# "Workspace Event", total 10 Event (sebelumnya 3). Tidak ada Event lama
\# yang diubah/dihapus.
\#
\# Keputusan User, Sesi 10.
\# ==============================================================================
\# RECONCILIATION NOTE (v1.5 -> v1.6) --- Sesi 11, audit CONFIGURATION_SPEC.md (C3)
\# ==============================================================================
\# CONFIGURATION_SPEC.md Section 18 mendefinisikan 6 Event Configuration
\# tambahan (RESET, BACKUP, RESTORED, IMPORTED, EXPORTED, INVALID) yang
\# belum terdaftar di Section 7. Diperbaiki: ditambahkan additive ke grup
\# "Configuration Event", total 9 Event (sebelumnya 3). Tidak ada Event
\# lama yang diubah/dihapus.
\#
\# Keputusan User, Sesi 11.
\# ==============================================================================
\# RECONCILIATION NOTE (v1.6 -> v1.7) --- Sesi 12, audit PLUGIN_SDK_SPEC.md (P1)
\# ==============================================================================
\# PLUGIN_SDK_SPEC.md Section 12 mendefinisikan 11 Event Plugin (DISCOVERED,
\# REGISTERED, INITIALIZED, STARTED, STOPPED, PAUSED, RESUMED, ENABLED,
\# DISABLED, UNLOADED, ERROR) yang belum pernah terdaftar di Section 7 ---
\# tidak ada grup "Plugin Event" sama sekali sebelumnya. STATE_MACHINE_SPEC.md
\# v1.1 (bagian LOADING_PLUGINS) sudah eksplisit mengantisipasi domino ini
\# sejak Sesi 3. Diperbaiki: ditambahkan grup baru "Plugin Event" (additive,
\# ditempatkan setelah Theme Event, sebelum Diagnostic Event), berisi 11
\# Event di atas apa adanya --- tidak ada Event lama yang diubah/dihapus.
\#
\# Keputusan User, Sesi 12.
\# ==============================================================================



\# ------------------------------------------------------------------------------



\# RECONCILIATION NOTE (v1.7 -> v1.8) --- pra-Stage 4 SMC_RECONCILIATION_WORKPLAN.md



\# ------------------------------------------------------------------------------



\# Section 7 (EVENT TYPES): grup "Order Block Event" ditambah EVT_OB_BREAK,



\# EVT_OB_RETEST, EVT_OB_FULLBREAK, EVT_OB_INTERACTION; EVT_OB_TOUCHED



\# ditandai DEPRECATED (tidak dihapus, hanya tidak boleh dipakai kode baru).



\# Grup "Fair Value Gap Event" ditambah EVT_FVG_DEEP_MITIGATION, EVT_FVG_BREAK,



\# EVT_FVG_INTERACTION. Additive only, tidak ada Event lama yang dihapus.



\# Pola "Hybrid Interaction Event" didokumentasikan sebagai catatan permanen



\# setelah grup Fair Value Gap Event: kategori Severity Struktural (per



\# engine, lihat RECONCILED_SMART_*_ENGINE_FINAL_*.txt) dapat Event dedicated,



\# kategori Ringan+Reaktif digabung 1 Event generic ber-Payload InteractionType.



\# Liquidity Event, Support & Resistance Event (belum ada grupnya), dan



\# Structure Event BELUM diupdate pola ini -- Severity Category ketiga engine



\# tersebut belum diformalkan di RECONCILED_*.txt masing-masing (PENDING,



\# lihat SMC_RECONCILIATION_WORKPLAN.md Section 4/5). Menyusul sesi berikutnya.



\#



\# Keputusan User (pemetaan Severity Order Block) dan Keputusan User (arsitektur



\# Hybrid EVT_*) --- sesi ini.



\# ==============================================================================



\# ------------------------------------------------------------------------------



\# RECONCILIATION NOTE (v1.8 -> v1.9) --- pra-Stage 4 SMC_RECONCILIATION_WORKPLAN.md, Liquidity



\# ------------------------------------------------------------------------------



\# Section 7 (EVENT TYPES): grup "Liquidity Event" ditambah 8 Event dedicated



\# (EVT_LIQUIDITY_DEEP_SWEEP, EVT_LIQUIDITY_FAKE_SWEEP, EVT_LIQUIDITY_BREAK,



\# EVT_LIQUIDITY_CONSUMPTION, EVT_LIQUIDITY_RETEST, EVT_LIQUIDITY_REDISTRIBUTION,



\# EVT_LIQUIDITY_REACCUMULATION) + 1 Event generic (EVT_LIQUIDITY_INTERACTION),



\# mengikuti pola Hybrid Interaction Event (lihat catatan setelah grup Fair



\# Value Gap Event). EVT_LIQUIDITY_SWEEP (Event lama) dipertahankan apa



\# adanya -- SweepType (Wick/Body/Partial/Full/False/Multiple) jadi field



\# Payload, bukan Event terpisah. Additive only, tidak ada Event lama yang



\# dihapus/diubah. Support & Resistance Event dan Structure Event masih



\# PENDING (lihat SMC_RECONCILIATION_WORKPLAN.md Section 4/5/6).



\#



\# Keputusan User (pemetaan Severity Liquidity, 12 tipe Event), sesi ini.



\# ==============================================================================



\# ------------------------------------------------------------------------------



\# RECONCILIATION NOTE (v1.9 -> v1.10) --- pra-Stage 4 SMC_RECONCILIATION_WORKPLAN.md, S&R



\# ------------------------------------------------------------------------------



\# Section 7 (EVENT TYPES): grup BARU "Support & Resistance Event" ditambah



\# (ditempatkan setelah Liquidity Event, sebelum Order Block Event) --



\# sebelumnya S&R Fact Layer tidak punya grup Event sendiri sama sekali di



\# dokumen ini, walau RECONCILED_SMART_SUPPORT___RESISTANCE_ENGINE_FINAL_v7.txt



\# sudah lama mendefinisikan SReactionEvent. Berisi EVT_SR_CREATED/UPDATED/



\# REMOVED (pola Zone lifecycle, sejajar Liquidity/OB/FVG) + EVT_SR_BREAK/



\# RETEST/FLIP/FALSE_BREAK/MULTIPLE_TEST (dedicated, Struktural) + EVT_SR_



\# INTERACTION (generic, Ringan+Reaktif), mengikuti pola Hybrid Interaction



\# Event. Additive only. Market Structure & Trend Event masih PENDING



\# (lihat SMC_RECONCILIATION_WORKPLAN.md Section 4/5/6).



\#



\# Keputusan User (pemetaan Severity Support & Resistance, 12 tipe Event), sesi ini.



\# ==============================================================================



\# ------------------------------------------------------------------------------



\# RECONCILIATION NOTE (v1.10 -> v1.11) --- Stage 4 SMC CLOSED TOTAL, Market Structure & Trend



\# ------------------------------------------------------------------------------



\# Section 7 (EVENT TYPES): grup "Structure Event" TIDAK ditambah Event baru



\# (berbeda dari 4 grup SMC lain sesi ini) -- engine Market Structure &



\# Trend tidak berbasis Interaction Engine Touch/Probe/dst, BOS/CHoCH sudah



\# inheren struktural by definition. Diperjelas: EVT_BOS Payload wajib



\# BOSType (Internal/External/Major/Minor), EVT_CHOCH Payload wajib



\# CHoCHType (Internal/External) -- konsisten preseden EVT_LIQUIDITY_SWEEP.



\#



\# Dengan ini Stage 4 (Event Catalog Mapping) SMC_RECONCILIATION_WORKPLAN.md



\# dinyatakan CLOSED TOTAL untuk seluruh 5 engine (Order Block, FVG,



\# Liquidity, Support & Resistance, Market Structure & Trend).



\#



\# Keputusan User (verifikasi Market Structure & Trend, tanpa Severity baru), sesi ini.



\# ==============================================================================



\# 1. PURPOSE



Event System merupakan mekanisme komunikasi utama seluruh Framework.



Seluruh module dilarang saling memanggil secara langsung.



Semua komunikasi harus dilakukan menggunakan Event.



Event System merupakan tulang punggung seluruh Framework.



Apabila Event System gagal maka Framework dianggap gagal.





==============================================================================

2\. OBJECTIVES

==============================================================================



Event System harus memenuhi syarat berikut.



• Loose Coupling



Module tidak mengetahui module lain.



• High Performance



Publish Event harus sangat ringan.



• Deterministic



Event selalu diproses dalam urutan yang sama.



• Modular



Module dapat ditambah atau dihapus tanpa mengubah Event Bus.



• Predictable



Aliran Event harus mudah dipahami.



• Debuggable



Seluruh Event dapat direkam dan dianalisa.





==============================================================================

3\. EVENT ARCHITECTURE

==============================================================================



Application



↓



Event Bus



↓



Dispatcher



↓



Subscriber



↓



Module





Module hanya melakukan dua hal.



Publish()



atau



Subscribe()





Module tidak pernah memanggil module lain.





==============================================================================

4\. COMPONENTS

==============================================================================



Event System terdiri dari.



\--------------------------------------------------



Event Bus



\--------------------------------------------------



Pusat komunikasi seluruh aplikasi.



Tugas:



• Register Subscriber



• Remove Subscriber



• Publish Event



• Broadcast Event



• Queue Event



• Dispatch Event





\--------------------------------------------------



Dispatcher



\--------------------------------------------------



Mengirim Event kepada Subscriber.



Dispatcher tidak mengetahui isi Event.



Dispatcher hanya mengetahui jenis Event.





\--------------------------------------------------



Subscriber



\--------------------------------------------------



Module yang menerima Event.



Subscriber hanya menerima Event yang didaftarkan.



Subscriber tidak mengetahui Publisher.





\--------------------------------------------------



Publisher



\--------------------------------------------------



Module yang menghasilkan Event.



Publisher tidak mengetahui siapa yang menerima Event.





\--------------------------------------------------



Event Queue



\--------------------------------------------------



Menyimpan Event sebelum diproses.



Queue menjamin urutan Event.





==============================================================================

5\. EVENT FLOW

==============================================================================



Contoh.



Trend Engine



↓



Publish



↓



EVT\_TREND\_CHANGED



↓



Event Bus



↓



Dispatcher



↓



Dashboard



↓



Renderer



↓



Signal Engine





Trend Engine tidak mengetahui Dashboard.



Dashboard tidak mengetahui Trend Engine.





==============================================================================

6\. EVENT LIFECYCLE

==============================================================================



Create Event



↓



Validate



↓



Push Queue



↓



Dispatch



↓



Subscriber Execute



↓



Completed



↓



Destroy





Seluruh Event mengikuti lifecycle di atas.





==============================================================================

7\. EVENT TYPES

==============================================================================



Framework mempunyai beberapa kelompok Event.



\--------------------------------------------------



Application Event



\--------------------------------------------------



EVT\_APP\_START



EVT\_APP\_READY



EVT\_APP\_PAUSE



EVT\_APP\_RESUME



EVT\_APP\_STOP



EVT\_APP\_EXIT





\--------------------------------------------------



Configuration Event



\--------------------------------------------------



EVT\_CONFIG\_LOAD



EVT\_CONFIG\_SAVE



EVT\_CONFIG\_CHANGED



EVT\_CONFIG\_RESET



EVT\_CONFIG\_BACKUP



EVT\_CONFIG\_RESTORED



EVT\_CONFIG\_IMPORTED



EVT\_CONFIG\_EXPORTED



EVT\_CONFIG\_INVALID





\--------------------------------------------------



Workspace Event



\--------------------------------------------------



EVT\_WORKSPACE\_LOAD



EVT\_WORKSPACE\_SAVE



EVT\_WORKSPACE\_CHANGED



EVT\_WORKSPACE\_CREATED



EVT\_WORKSPACE\_RENAMED



EVT\_WORKSPACE\_DELETED



EVT\_WORKSPACE\_BACKUP



EVT\_WORKSPACE\_RESTORED



EVT\_WORKSPACE\_IMPORTED



EVT\_WORKSPACE\_EXPORTED





\--------------------------------------------------



Chart Event



\--------------------------------------------------



EVT\_CHART\_OPEN



EVT\_CHART\_CLOSE



EVT\_CHART\_REFRESH



EVT\_CHART\_REDRAW





\--------------------------------------------------



Market Event



\--------------------------------------------------



EVT\_TICK



EVT\_NEW\_BAR



EVT\_SYMBOL\_CHANGED



EVT\_TIMEFRAME\_CHANGED



EVT\_PRICE\_CHANGED





\--------------------------------------------------



Structure Event



\--------------------------------------------------



EVT\_STRUCTURE\_CHANGED



EVT\_TREND\_CHANGED



EVT\_BOS



EVT\_CHOCH





EVT\_BOS Payload WAJIB membawa field BOSType (enum: Internal/External/

Major/Minor). EVT\_CHOCH Payload WAJIB membawa field CHoCHType (enum:

Internal/External). Ditegaskan pra-Stage 4 SMC_RECONCILIATION_WORKPLAN.md

sesi ini, konsisten dengan preseden EVT\_LIQUIDITY\_SWEEP (SweepType di

Payload, bukan Event terpisah per subtipe) -- lihat RECONCILED_SMART_

MARKET_STRUCTURE___TREND_ENGINE_FINAL_v6.txt Module STRUCTURE QUALITY.



\--------------------------------------------------



Liquidity Event



\--------------------------------------------------



EVT\_LIQUIDITY\_CREATED



EVT\_LIQUIDITY\_UPDATED



EVT\_LIQUIDITY\_REMOVED



EVT\_LIQUIDITY\_SWEEP



EVT\_LIQUIDITY\_DEEP\_SWEEP



EVT\_LIQUIDITY\_FAKE\_SWEEP



EVT\_LIQUIDITY\_BREAK



EVT\_LIQUIDITY\_CONSUMPTION



EVT\_LIQUIDITY\_RETEST



EVT\_LIQUIDITY\_REDISTRIBUTION



EVT\_LIQUIDITY\_REACCUMULATION



EVT\_LIQUIDITY\_INTERACTION





\--------------------------------------------------



Support & Resistance Event



\--------------------------------------------------



EVT\_SR\_CREATED



EVT\_SR\_UPDATED



EVT\_SR\_REMOVED



EVT\_SR\_BREAK



EVT\_SR\_RETEST



EVT\_SR\_FLIP



EVT\_SR\_FALSE\_BREAK



EVT\_SR\_MULTIPLE\_TEST



EVT\_SR\_INTERACTION





\--------------------------------------------------



Order Block Event



\--------------------------------------------------



EVT\_OB\_CREATED



EVT\_OB\_UPDATED



EVT\_OB\_INVALIDATED



EVT\_OB\_BREAK



EVT\_OB\_RETEST



EVT\_OB\_FULLBREAK



EVT\_OB\_INTERACTION



EVT\_OB\_TOUCHED (DEPRECATED -- lihat catatan Hybrid Interaction Event di bawah, jangan dipakai di kode baru)





\--------------------------------------------------



Fair Value Gap Event



\--------------------------------------------------



EVT\_FVG\_CREATED



EVT\_FVG\_DEEP\_MITIGATION



EVT\_FVG\_BREAK



EVT\_FVG\_FILLED



EVT\_FVG\_INTERACTION



EVT\_FVG\_INVALIDATED



SMC Domain Engine (Order Block, FVG) memakai pola Hybrid Interaction Event

(Keputusan User, pra-Stage 4 SMC\_RECONCILIATION\_WORKPLAN.md): tiap engine

mengklasifikasi Interaction-nya ke 3 kategori Severity (Ringan/Reaktif/

Struktural, lihat CODING\_STANDARD.md konvensi TA\_SEVERITY\_WEIGHT\_\*). Kategori

Struktural mendapat Event Bus event dedicated per tipe (mis. EVT\_OB\_BREAK,

EVT\_OB\_RETEST, EVT\_OB\_FULLBREAK) karena frekuensinya rendah dan tiap tipe

perlu direaksi berbeda oleh Module lain (Signal Engine, Lifecycle Engine).

Kategori Ringan dan Reaktif digabung 1 event generic per engine (EVT\_OB\_

INTERACTION, EVT\_FVG\_INTERACTION) dengan Payload membawa field

InteractionType (enum) supaya Event Bus tidak flooding dengan event bertipe

sempit untuk Interaction berfrekuensi tinggi (Touch/Probe/Reject/Absorb/dst).

EVT\_OB\_TOUCHED DEPRECATED, digantikan EVT\_OB\_INTERACTION dengan

InteractionType = Touch. Pola ini WAJIB diikuti Liquidity, Support &

Resistance, dan Market Structure & Trend Event saat Severity Category

masing-masing selesai diformalkan (lihat SMC\_RECONCILIATION\_WORKPLAN.md

Stage 4, status: CLOSED TOTAL untuk seluruh 5 engine SMC per v1.11).



\--------------------------------------------------



Signal Event



\--------------------------------------------------



EVT\_SIGNAL\_CREATED



EVT\_SIGNAL\_UPDATED



EVT\_SIGNAL\_CONFIRMED



EVT\_SIGNAL\_CANCELLED



EVT\_SIGNAL\_EXPIRED





\--------------------------------------------------



Trade Event



\--------------------------------------------------



EVT\_ORDER\_SEND



EVT\_ORDER\_OPENED



EVT\_ORDER\_CLOSED



EVT\_ORDER\_MODIFIED



EVT\_SL\_HIT



EVT\_TP\_HIT





\--------------------------------------------------



GUI Event



\--------------------------------------------------



EVT\_BUTTON\_CLICK



EVT\_CHECKBOX\_CHANGED



EVT\_SLIDER\_CHANGED



EVT\_TAB\_CHANGED



EVT\_PANEL\_MOVED



EVT\_PANEL\_RESIZED



EVT\_WINDOW\_OPENED



EVT\_WINDOW\_CLOSED



EVT\_TEXT\_CHANGED



EVT\_MENU\_SELECTED



EVT\_FOCUS\_CHANGED



EVT\_SHORTCUT\_TRIGGERED





\--------------------------------------------------



Drawing Event



\--------------------------------------------------



EVT\_DRAW\_CREATE



EVT\_DRAW\_UPDATE



EVT\_DRAW\_DELETE



EVT\_DRAW\_SHOW



EVT\_DRAW\_HIDE



EVT\_DRAW\_SELECT



EVT\_DRAW\_UNSELECT



EVT\_DRAW\_LAYER\_CHANGE



EVT\_DRAW\_REFRESH



EVT\_DRAW\_ANIMATION\_END





\--------------------------------------------------



Object Event



\--------------------------------------------------



EVT\_OBJECT\_REGISTERED



EVT\_OBJECT\_REMOVED



EVT\_OBJECT\_DESTROYED



EVT\_OBJECT\_SELECTED



EVT\_OBJECT\_UNSELECTED



EVT\_OBJECT\_LOCKED



EVT\_OBJECT\_UNLOCKED



EVT\_OBJECT\_VISIBLE



EVT\_OBJECT\_HIDDEN





Object Event dipublish oleh Object Registry (lihat OBJECT\_REGISTRY\_SPEC.md)

untuk perubahan state yang bersifat jarang dan wajib direaksi Module lain

(GUI, Dashboard, Drawing).



Perubahan frekuensi tinggi (Update data, Move posisi) SENGAJA TIDAK

mempunyai Event Bus event sendiri untuk mencegah Event Bus flooding pada

target 10.000+ object (lihat OBJECT\_REGISTRY\_SPEC.md Section 18). Modul

yang butuh detail perubahan tersebut memakai Event domain asal yang sudah

membawa payload lengkap (contoh: EVT\_DRAW\_UPDATE untuk perubahan geometry

Drawing Object).





\--------------------------------------------------



Theme Event



\--------------------------------------------------



EVT\_THEME\_LOADED



EVT\_THEME\_CHANGED



EVT\_THEME\_APPLIED



EVT\_THEME\_IMPORTED



EVT\_THEME\_EXPORTED



EVT\_THEME\_RESET



EVT\_THEME\_UPDATED



Theme Event dipublish oleh Theme Service (SERVICE\_CONTAINER\_SPEC.md

Section 6, Core Service; katalog lengkap lihat THEME\_SYSTEM\_SPEC.md

Section 20). Seluruh Event bersifat frekuensi rendah (user/state-driven),

tidak ada risiko flooding Event Bus. GUI Framework, Drawing Engine, dan

Dashboard subscribe ke EVT\_THEME\_CHANGED/EVT\_THEME\_APPLIED untuk re-apply

Style Token ke seluruh Widget/Drawing yang sedang Alive — Widget tidak

pernah menyimpan warna/style secara hardcoded.



\--------------------------------------------------



Plugin Event



\--------------------------------------------------



EVT\_PLUGIN\_DISCOVERED



EVT\_PLUGIN\_REGISTERED



EVT\_PLUGIN\_INITIALIZED



EVT\_PLUGIN\_STARTED



EVT\_PLUGIN\_STOPPED



EVT\_PLUGIN\_PAUSED



EVT\_PLUGIN\_RESUMED



EVT\_PLUGIN\_ENABLED



EVT\_PLUGIN\_DISABLED



EVT\_PLUGIN\_UNLOADED



EVT\_PLUGIN\_ERROR



Plugin Event dipublish oleh Plugin Manager (SERVICE\_CONTAINER\_SPEC.md

Section 8, tahap tetap sebelum Application Ready; katalog lengkap dan

definisi Lifecycle lihat PLUGIN\_SDK\_SPEC.md Section 6 \& 12). EVT\_PLUGIN\_ERROR

membawa Error Code resmi format PLUGIN-XXX (lihat ERROR\_HANDLING\_SPEC.md

Section 4 \& 8, kategori Plugin Error).



\--------------------------------------------------



Diagnostic Event



\--------------------------------------------------



EVT\_WARNING



EVT\_ERROR



EVT\_FATAL



EVT\_LOG





==============================================================================

8\. EVENT PRIORITY

==============================================================================



Framework menggunakan prioritas.



CRITICAL



HIGH



NORMAL



LOW



BACKGROUND





Dispatcher wajib memproses Event sesuai prioritas.





==============================================================================

9\. EVENT ORDER

==============================================================================



Untuk Event dengan prioritas sama.



FIFO digunakan.



First In



↓



First Out



Urutan Event tidak boleh berubah.





==============================================================================

10\. EVENT RULES

==============================================================================



Rule 1



Event harus Immutable.



Isi Event tidak boleh diubah setelah dipublish.



\--------------------------------------------------



Rule 2



Subscriber tidak boleh mengubah Event.



\--------------------------------------------------



Rule 3



Subscriber tidak boleh Publish Event yang sama secara rekursif.



\--------------------------------------------------



Rule 4



Publisher tidak mengetahui Subscriber.



\--------------------------------------------------



Rule 5



Subscriber boleh lebih dari satu.



\--------------------------------------------------



Rule 6



Event tidak boleh membawa object besar.



Gunakan Data Contract.



\--------------------------------------------------



Rule 7



Event Name harus unik.



\--------------------------------------------------



Rule 8



Event wajib mempunyai Timestamp.





==============================================================================

11\. EVENT NAMING

==============================================================================



Format.



EVT\_CATEGORY\_ACTION



Contoh.



EVT\_SIGNAL\_CREATED



EVT\_TREND\_CHANGED



EVT\_OB\_CREATED



EVT\_GUI\_BUTTON\_CLICK



EVT\_WORKSPACE\_CREATED





==============================================================================

12\. EVENT DATA

==============================================================================



Setiap Event minimal memiliki.



Event ID



Event Type



Timestamp



Priority



Source Module



Target (optional)



Payload



Status





Payload menggunakan Data Contract.





==============================================================================

13\. EVENT LOOP PROTECTION

==============================================================================



Framework harus mencegah.



A



↓



Publish



↓



B



↓



Publish



↓



A



↓



Publish



↓



Infinite Loop





Event Bus wajib memiliki proteksi terhadap loop.





==============================================================================

14\. DEBUGGING

==============================================================================



Developer Mode harus dapat menampilkan.



• Event Count



• Queue Size



• Dispatch Time



• Average Dispatch Time



• Slow Subscriber



• Lost Event



• Duplicate Event



• Event History





==============================================================================

15\. PERFORMANCE TARGET

==============================================================================



Publish Event



O(1)



Subscriber Lookup



O(1)



Dispatch



Seminimal mungkin.



Queue



Lock Free bila memungkinkan.



Tidak boleh melakukan Dynamic Allocation secara terus menerus.





==============================================================================

16\. FUTURE EXTENSION

==============================================================================



Event Recording



Event Replay



Network Event



Remote Event



Plugin Event



AI Event



Cloud Event





Semua Extension harus menggunakan Event Bus yang sama.





==============================================================================

17\. DOCUMENT STATUS

==============================================================================



Version



1.1 (RECONCILED)



Status



ARCHITECTURE LOCK



Dokumen ini menjadi standar komunikasi seluruh module Framework.



Seluruh spesifikasi berikutnya wajib mengikuti Event System ini.
