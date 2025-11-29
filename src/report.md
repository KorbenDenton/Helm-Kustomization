## Part 1. Развертывание приложения с помощью Kustomize  
1) Получаем ВМки с развернутым кластером  
    ![Alt text](<screens/Снимок экрана 2025-11-21 в 16.09.34.png>)
    ![Alt text](<screens/Снимок экрана 2025-11-21 в 16.15.36.png>)

2) Перенесем манифесты с предыдущего задания  
    ![Alt text](<screens/Снимок экрана 2025-11-21 в 16.09.49.png>)

3) Устанавливаем `kustomize` на мастер ноду  
    ![Alt text](<screens/Снимок экрана 2025-11-21 в 16.09.11.png>)

4) Создадим скелет проекта с конфигурациями в `base` и в `production`  
    ![Alt text](<screens/Снимок экрана 2025-11-21 в 17.21.16.png>)

5) Пишем базовые и оверлейные конфигурации для kustomize  
    - base/kustomization.yaml  
    ![Alt text](<screens/Снимок экрана 2025-11-21 в 20.21.15.png>)
    Убедимся, что итоговый `yaml` корректно собирается и предупреждений нет
    ![Alt text](<screens/Снимок экрана 2025-11-21 в 20.22.08.png>)
    - overlays/production/kustomization.yaml  
    ![Alt text](<screens/Снимок экрана 2025-11-21 в 20.11.56.png>)  
    Убедимся, что итоговый `yaml` корректно собирается и предупреждений нет  
    ![Alt text](<screens/Снимок экрана 2025-11-21 в 20.25.40.png>)

6) Создадим `replicas-patch.yaml` в overlays/production, переопределим в нем кол-во реплик и тип сервиса
    ![Alt text](<screens/Снимок экрана 2025-11-21 в 21.03.27.png>)

7) Соберем результирующий конфигурационный файл, учитывая оверлей production  
    ![Alt text](<screens/Снимок экрана 2025-11-21 в 20.15.54.png>)

8) Выполняем команду ниже, чтобы применить `kustomize.yaml` для production среды 
    <pre>kubectl apply -k .</pre>
    ![alt text](screens/image.png)  
    ![alt text](screens/image-1.png)
9) Запустим функциональные тесты Postman, чтобы удостовериться в работоспособности приложения  
    ![alt text](screens/image-2.png)

## Part 2. Развертывание приложения с помощью Helm  
1) Получаем ВМки с развернутым кластером  
    ![Alt text](<screens/Снимок экрана 2025-11-21 в 16.09.34.png>)
    ![Alt text](<screens/Снимок экрана 2025-11-21 в 16.15.36.png>)

2) Перенесем манифесты с предыдущего задания  
    ![Alt text](<screens/Снимок экрана 2025-11-21 в 16.09.49.png>)  

3) Установка `helm` на локальной машине и проверка работоспособности  
    ![alt text](screens/image1.png)  
    ![alt text](screens/image2.png)  
    Добавим репозиторий и обновим  
    ![alt text](screens/image3.png)  

4) Создадим `helm-чарт` и шаблоны для своего приложения с помощью команды `helm create`  
    ![alt text](screens/image4.png)

5) Отредактируем файл `values.yaml` на диаграмме под себя и опишем объекты развертывания и сервисов в директории шаблонов (templates), удалив созданные автоматически  
    - `values.yaml`  
        ![alt text](screens/image5.png)
        ![alt text](screens/image6.png)  
    - `templates`  
        ![alt text](screens/image7.png)
        ![alt text](screens/image8.png)
    - Проверяем корректность yaml-файлов  
        ![alt text](screens/image9.png)   
        ![alt text](screens/image10.png)  
        Ошибок нет
6) Упакуем `helm-чарт` с помощью команды ниже для создания файла `*.tgz`, содержащего чарт и его зависимости  
    <pre>helm package reservation-app</pre>  
    Собственно, сам файл с зависимостямии  
    ![alt text](screens/image11.png)        

7) Теперь развернем этот же helm-чарт с помощью команды ниже, указав при этом произвольный namespace и release-name  
    <pre>helm install reservation-app ./reservation-app-1.tgz --namespace test --create-namespace</pre>  
    ![alt text](screens/image12.png)  

8) Проверим статус развернутого приложения
    ![alt text](screens/image13.png)  

9) Внесём как минимум одно изменение в `values.yaml` и выполним `helm upgrade`  
    - Менять будем количество реплик для `gateway`, смотрим сколько реплик сейчас
    ![alt text](screens/image14.png)  
    - Редактируем `values.yaml`  
    ![alt text](screens/image15.png)
    - Выполняем `helm upgrade` и смотрим кол-во реплик  
    ![alt text](screens/image16.png)
    ![alt text](screens/image17.png)

10) Запустим функциональные тесты Postman, чтобы удостовериться в работоспособности приложения  
    ![alt text](screens/image18.png)    
