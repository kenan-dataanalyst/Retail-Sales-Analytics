1)--Hər kateqoriyanin ümumi gəlirə töhvəsi və faizini hesabla.


 
SELECT product_category,
       count(DISTINCT transaction_id) AS total_transaction,
       round(sum(total_amount),2) AS total_revenue,
       round(avg(total_amount),2) AS avg_order_value,
       round(ratio_to_report(sum(total_amount)) OVER () * 100,2) AS revenue_percentage
  FROM NEW_RETAIL_DATA
 WHERE product_category IS NOT NULL AND customer_id IS NOT NULL AND product_category IS NOT null
 GROUP BY  product_category
 ORDER BY total_revenue desc;

Əldə edilən nəticələr göstərir ki, Electronics kateqoriyası 23.63% gəlir payı və ən yüksək əməliyyat sayı ilə biznesin əsas drayveridir. 
Qalan dörd kateqoriya (Clothing, Books, Home Decor və Grocery) isə ümumi gəlirin təxminən 76%-ni bərabər şəkildə bölüşdürərək stabil və proqnozlaşdırıla bilən tələbat formalaşdırır. 
Maraqlıdır ki, bütün kateqoriyalar üzrə orta səbət dəyəri (~1,368) eynidir, bu da müştərilərin xərcləmə vərdişlərinin kateqoriyadan asılı olmayaraq sabit olduğunu göstərir.
Gələcəkdə əsas diqqət Electronics üzrə stok və marketinq dəstəyinin artırılmasına, digər kateqoriyalarda isə əlavə məhsul satışları (cross-sell) ilə səbət dəyərinin yüksəldilməsinə yönəldilməlidir.
 

2.--Müştəri qruplarının (customer_segment) ümumi xərclərini, müştəri sayını və hər müştəriyə düşən orta xərci hesabla.


SELECT customer_segment,
       count(DISTINCT customer_id) AS total_customer,
       count(transaction_id) AS total_orders,
       round(sum(total_amount),2) AS total_spent,
       round(sum(total_amount) / count(DISTINCT customer_id),2) AS spend_per_customer,
       round(avg(total_amount),2) AS avg_order_value
  FROM new_retail_data
 WHERE customer_segment IS NOT NULL
   AND transaction_id IS NOT NULL
   AND customer_id IS NOT null
 GROUP BY customer_segment
 ORDER BY total_spent DESC;

Əldə edilən nəticələr göstərir ki, Regular (Adi) müştəri seqmenti həm ən çox müştəri sayı, həm sifariş həcmi, həm də ümumi gəlirə verdiyi pay (~199.5 milyon) baxımından biznesin əsas bazasını təşkil edir.
Maraqlıdır ki, New (Yeni) müştərilər hətta Premium müştəriləri müştəri sayı və ümumi gəlir baxımından üstələyərək ikinci yerdə qərarlaşıb ki, bu da müştəri axınının güclü olduğunu göstərir.
Gələcək strategiyada yeni müştəriləri (New) daimi müştəriyə çevirmək və onlarda səbət dəyərini artırmaq üçün xüsusi loyallıq proqramları tətbiq edilməlidir.
  
       
3.--Şirkətə ən çox gəlir gətirən top müştərilərin siyahısını, sifariş sayını və ümumi xərclərini çıxar.

SELECT customer_id,
       min(name) AS customer_name,
       count(DISTINCT transaction_id) AS total_orders,
       sum(total_amount) AS lifetime_value,
       round(avg(total_amount),2) AS avg_order_size
  FROM new_retail_data
 WHERE customer_id IS NOT NULL AND transaction_id IS NOT null
 GROUP BY customer_id
 ORDER BY lifetime_value DESC;

əldə edilən nəticələr göstərir ki, yüksək tezlikli və 20K+ xərcləyən müştərilər gəlirin əsas dayağıdır, az əməliyyatla yüksək orta çekə malik VIP qruplar isə fərdi yanaşma tələb edir.
Siyahıda əməliyyat məlumatları boş olan çoxsaylı qeydiyyatlar mövcuddur ki, bu da ilk təmasdan sonra itirilən potensial müştərilərin (lead-lərin) varlığını göstərir.
Fəaliyyətsiz və ya tək əməliyyatla dayanan müştərilərin geri qazanılması üçün xüsusi re-engagement kampaniyalarına ciddi ehtiyac var.
Nəticə etibarilə, resursların kütləvi reklamlara deyil, məhz yüksək dəyərli müştəri qruplarının saxlanılmasına və orta çekin artırılmasına yönəldilməsi daha səmərəli olar.

4.--İllər və aylar üzrə ümumi sifarişlərin sayını və aylıq gəlir dinamikasını izləmək.

SELECT year,
       MONTH,
       count(DISTINCT transaction_id) AS total_orders,
       round(sum(total_amount),2) AS monthly_orders,
       round(avg(total_amount),2) AS avg_monthly_order
  FROM new_retail_data
 WHERE transaction_id IS NOT NULL AND customer_id IS NOT null
      AND yEAR IS NOT NULL AND MONTH IS NOT NULL
  GROUP BY YEAR,MONTH
  ORDER BY YEAR,MONTH;

Əldə edilən nəticələr göstərir ki, 2023-cü il boyunca satışlar bütün aylar üzrə stabil və yüksək həcmdə davam etdiyi halda, 2024-cü ildə yalnız ilin əvvəlində (Yanvar-Fevral) güclü aktivlik qeydə alınmışdır.
2024-cü ilin İyun ayından etibarən isə sifariş sayı və ümumi aylıq gəlir kəskin şəkildə minimum səviyyələrə enərək demək olar ki, dayanmışdır.
Bunun əksinə olaraq, 2024-cü ilin payız-qış aylarında əməliyyat sayı azalsa da, bəzi aylarda (məsələn, Sentyabr) orta çek dəyərinin (1638+) nisbətən yüksək olması tək-tük bahalı əməliyyatların həyata keçirildiyini göstərir. 
Nəticə etibarilə, şirkət 2024-cü ilin ortalarından etibarən baş verən bu kəskin müştəri və gəlir itkisinin səbəblərini dərhal araşdırmalı və əməliyyat həcmini bərpa etmək üçün təcili strategiya qurmalıdır.
       

5.--Hansı ödəniş və ya çatdırılma üsulunun daha çox üstünlük təşkil etdiyini və nə qədər gəlir gətirdiyini müəyyən etmək.

  SELECT payment_method,
         shipping_method,
         count(distinct transaction_id) AS total_orders,
         sum(total_amount) AS total_revenue
    FROM new_retail_data
   WHERE payment_method IS NOT NULL AND TRANSACTION_id IS NOT NULL AND customer_id IS NOT null
   GROUP BY payment_method,
           shipping_method
   ORDER BY total_revenue DESC;


nəticələr göstərir ki, ödəniş üsulları arasında ən yüksək əməliyyat həcmi və gəlir məhz Credit Card ödənişlərinə məxsusdur. Buna baxmayaraq, Debit Card və Cash ödənişləri də ümumi sifarişlərin böyük bir hissəsini təşkil edərək sabit və güclü dövriyyə yaradır. 
PayPal isə digər əsas ödəniş üsulları ilə müqayisədə bütün çatdırılma növlərində nisbətən aşağı, lakin bir-birinə çox yaxın və stabil göstəricilərə malikdir.
Siyahının sonunda isə çatdırılma növü qeyd olunmayan (boş) əməliyyatların sayı çox azdır ki, bu da məlumat bazasında kiçik texniki boşluqların olduğunu göstərir.


6.--Bütün əməliyyatların ümumi orta məbləğindən daha yüksək məbləğdə alış edən əməliyyatları tapmaq.

SELECT transaction_id,
       customer_id,
       product_category,
       round(total_amount,2) AS total_amount
  FROM new_retail_data
 WHERE transaction_id IS NOT NULL
   AND customer_id IS NOT NULL
   AND total_amount > (SELECT avg(total_amount)
                         FROM new_retail_data
                        WHERE TRANSACTION_id IS NOT NULL
                          AND customer_id IS NOT NULL);

əldə edilən nəticələr göstərir ki, ümumi orta məbləğdən (təxminən 1,368+) yuxarı alış edən əməliyyatlar bütün əsas kateqoriyalar (Electronics, Home Decor, Grocery, Clothing və Books) üzrə yayılıb və əksəriyyəti 1,400-4,900 aralığında dəyişir. 
Bəzi əməliyyatlarda müştəri ID-si və ya kateqoriyanın boş qalması bazada qismən natamam qeydlərin olduğunu göstərir.
Bu yüksək dəyərli sifarişlər şirkətin gəlir marjasını artıran əsas əməliyyatlar olduğu üçün həmin məhsulların stokda davamlılığı və xüsusi təkliflərlə dəstəklənməsi məqsədəuyğundur.


7.--Müştəri Seqmentlərinin Kateqoriya Üzrə Gəlir Paylanması.

SELECT customer_segment,
       product_category,
       count(DISTINCT transaction_id) AS total_orders,
       round(sum(total_amount),2) AS total_revenue,
       round(avg(total_amount),2) AS avg_order_value
  FROM new_retail_data 
 WHERE transaction_id IS NOT NULL
   AND customer_id IS NOT NULL
   AND customer_segment IS NOT NULL
   AND product_category IS NOT NULL 
   AND total_amount IS NOT null
GROUP BY customer_segment,
         product_category
ORDER BY total_revenue DESC;

	

Nəticələr göstərir ki, Regular seqmenti bütün kateqoriyalar üzrə — xüsusilə Electronics (~48.8M) və Grocery (~41.9M) sahəsində — ən yüksək sifariş sayı və ümumi gəlirlə aparıcı mövqedədir.
New seqmenti ümumi gəlir və əməliyyat həcminə görə Premium seqmentini qabaqlayaraq ikinci yerdə qərarlaşıb ki, bu da yeni müştəri cəlb etmənin güclü olduğunu, lakin premium müştərilərin sifariş sayının məhdud qaldığını göstərir.
Maraqlıdır ki, seqment və kateqoriyadan asılı olmayaraq orta sifariş məbləği (~1,350–1,382) bir-birinə çox yaxındır, yəni gəlir fərqi əsasən sifariş həcmi ilə formalaşır.
      

8.--Təkrar Alış Edən Müştərilər vs. Tək Sifariş Verənlər.

WITH customer_stats AS (
     SELECT customer_id,
            count(DISTINCT transaction_id) AS order_count,
            sum(total_amount) AS total_spent
       FROM new_retail_data 
      WHERE customer_id IS NOT NULL
        AND transaction_id IS NOT NULL 
     GROUP BY customer_id
)
SELECT CASE WHEN order_count=1 THEN 'Single Order'
            ELSE 'Repeat Customer'
       END AS customer_type,
       count(customer_id) AS customer_count,
       round(sum(total_spent),2) AS total_revenue
  FROM customer_stats
 GROUP BY CASE WHEN order_count=1 THEN 'Single Order'
               ELSE 'Repeat Customer'
          END 
 ORDER BY total_revenue DESC;


Əldə edilən nəticələr göstərir ki, Repeat Customer qrupu (76,909 müştəri) ümumi müştəri bazasının böyük əksəriyyətini (~87.6%) və demək olar ki, bütün gəlirin (~397  milyon, təxminən 96.4%) əsas mənbəyini təşkil edir.
Single Order qrupunda (10,844 müştəri) isə müştəri sayı az olmaqla yanaşı, gəlirə töhfəsi (~14.8 milyon) cəmi ~3.6% səviyyəsində qalır.
Bu fərq təkrar alışların biznesin maliyyə dayanıqlığı üçün nə qədər kritik olduğunu göstərir və yeni gələn və ya ilk dəfə alış edən müştərilərin təkrar alışa cəlb edilməsinə fokuslanmaq ən yüksək gəlir artımı potensialı yaradır.


9.--Ümumi Orta Çekdən Yüksək Göstəriciyə Malik Kateqoriyalar.

SELECT product_category,
       count(DISTINCT transaction_id) AS total_orders,
       round(sum(total_amount),2) AS total_revenue,
       round(avg(total_amount),2) AS avg_order_value
  FROM new_retail_data
 WHERE product_category IS NOT NULL
   AND customer_id IS not NULL
   AND transaction_id IS NOT null
GROUP BY product_category
HAVING avg(total_amount) > (SELECT avg(total_amount)
                              FROM new_retail_data
                             WHERE transaction_id IS NOT NULL
                               AND customer_id IS NOT null)
ORDER BY avg_order_value DESC;

Bu nəticələr Electronics və Clothing kateqoriyalarında yüksək dəyərli səbət stimullarını və kampaniyaları genişləndirməyin, digər kateqoriyalarda isə orta çeki artırmağa yönəlmiş paket təklifləri tətbiq etməyin faydalı olacağını təsdiqləyir.





CREATE OR REPLACE VIEW vw_retail_powerbi AS
SELECT transaction_id,
       customer_id,
       name AS customer_name,
       product_category,
       customer_segment,
       year,
       month,
       payment_method,
       shipping_method,
       round(total_amount, 2) AS total_amount
  FROM new_retail_data
 WHERE transaction_id IS NOT NULL
   AND customer_id IS NOT NULL;


SELECT * FROM vw_retail_powerbi;


       