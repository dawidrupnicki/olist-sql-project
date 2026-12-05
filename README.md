# Olist E-Commerce - Analiza danych - projekt w PostgreSQL

## Co to jest Olist i co dokładnie analizowałem?

Olist to brazylijski portal e-commerce, który pomaga małym sprzedawcom wystawiać swoje produkty na duże marketplace'y typu Amazon itp. w zamian za prowizję.

Moja analiza składa się z 3 zapytań w pliku `02_tasks.sql` (i jednego dodatkowego zapytania w komentarzu), wnioski zapisałem poniżej.

Projekt bazowałem na danych dostępnych publicznie na [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (~100k zamówień z lat 2016-2018).

## Jak uruchomić

Pobierz dane z Kaggle i wrzuć wszystkie pliki CSV do folderu `data/`.
Potem odpal `setup.bat` - utworzy bazę `olist` i załaduje dane (skrypt zakłada PostgreSQL 18, ścieżkę do `psql.exe` można zmienić w pliku).

## Model danych

![Schemat bazy](ERD.png)

## Wnioski

Na podstawie zapytań 1-3 (analiza sprzedaży, kategorii i opóźnień):

- Bazując na danych z 2017 roku, platforma Olist rozwijała się w bardzo dynamicznym tempie. Liczba zamówień w styczniu 2017 wyniosła 750, a w listopadzie i grudniu zawrotne 7 289 i 5 513.
- Top 3 kategorie produktów, z których Olist ma największe przychody, to: zdrowie i uroda (ok. 1,23 mln BRL), zegarki i prezenty (ok. 1,17 mln BRL) oraz tekstylia domowe (ok. 1,02 mln BRL).
- Opóźnienia w dostawach mocno różnią się w zależności od stanu: w stanach północno-wschodnich (CE 13,8%, BA 12,2%) i w RJ (12,1%) zdarzają się ok. 3 razy częściej niż w stanach wokół São Paulo (SP 4,5%, MG 4,6%, PR 4,0%). Do tego trwają dłużej: mediana 7-10 dni wobec 5 dni.

reszta TBD
