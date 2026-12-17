SELECT * FROM manufacturing_dataset.fact_productions;

-- combined specific columns i needed --

create table comined_data as 
select a.*,b.Buyer_Name,b.Region,b.Founded_Year,b.Segment,
c.Customer_Name,c.Customer_Type,c.City,c.`Active`,
d.`Day`,d.Day_Name,d.Week_Num,d.Month_Num,d.Month_Name,d.`Quarter`,d.`Year`,d.Is_Weekend,d.`Season`,
e.Dept_Name,e.Category,e.Head_Count_Range,e.`Floor`,
f.Employee_Name,f.Department,f.`Level`,
g.Item_Name,g.Department_Name,g.Item_Category,
h.Avg_Daily_Cost,h.Machine_Type,h.`Status`,
i.Operation_Name,i.Standard_Cost_Per_Hour,i.Is_Automated from fact_productions a join dim_buyer b 
on b.ï»¿Buyer_ID=a.Buyer_ID join dim_customers c on c.ï»¿Customer_Code=a.Customer_Code 
join dim_date d on d.`ï»¿Date`=a.Date_FK join dim_department e on e.ï»¿Dept_ID=a.Dept_ID
join dim_employee f on f.ï»¿Employee_Code=a.Employee_Code 
join dim_item g on g.ï»¿Item_Code=a.Item_Code
join dim_mechine h on h.ï»¿Machine_Code = a.Machine_Code join dim_operation i on i.ï»¿Operation_Code=a.Operation_Code; 

-- cleaning process --

SELECT COUNT(*) AS all_rows, COUNT(ï»¿Doc_Num) AS real_rows FROM comined_data;

delete from comined_data where ï»¿Doc_Num is  null;


-- standerdised some f the codes in the dataset --

SELECT COUNT(*) AS rows_to_change
FROM fact_Productions
WHERE Machine_Code = 'MC0010';

SELECT COUNT(*) AS rows_to_change
FROM fact_Productions
WHERE Operation_Code = 'OP0010';

set sql_safe_updates = 0;
update comined_data 
set Machine_Code = "MC010"
WHERE Machine_Code = "MC0010";

update comined_data
set Operation_Code = "OP010"
where machine_code = "OP0010";
set sql_safe_updates = 1;


-- manufacturing kpi sql queries --


create view productionandrejection_kpi as
SELECT 
    SUM(Produced_Qty) AS total_produced,
    SUM(Rejected_Qty) AS total_rejected,
    ROUND(
        SUM(Rejected_Qty) / NULLIF(SUM(Produced_Qty), 0) * 100,
        2
    ) AS rejection_rate_pct
FROM comined_data
WHERE ï»¿Doc_Num IS NOT NULL;


create view wastage as 
SELECT
    ROUND(
        SUM(Rejected_Qty) / NULLIF(SUM(Processed_Qty), 0) * 100,
        2
    ) AS wastage_pct,

    ROUND(
        SUM(Rejected_Qty) /
        NULLIF(SUM(Produced_Qty) - SUM(Rejected_Qty), 0) * 100,
        2
    ) AS total_wastage_pct
FROM comined_data
WHERE ï»¿Doc_Num IS NOT NULL;


create view On_time_delivery as 
SELECT
    ROUND(
        SUM(CASE 
                WHEN Delivery_Status = 'On Time' THEN 1 
                ELSE 0 
            END) / NULLIF(COUNT(*), 0) * 100,
        2
    ) AS on_time_pct
FROM comined_data
WHERE ï»¿Doc_Num IS NOT NULL;


create view Top5_machines_by_rejectedquantity as
SELECT
    Machine_Code,
    SUM(Rejected_Qty) AS total_rejected
FROM comined_data
WHERE ï»¿Doc_Num IS NOT NULL
GROUP BY Machine_Code
ORDER BY total_rejected DESC
LIMIT 5;


create view Departmentrejection_rate as
SELECT
    d.Dept_Name,
    SUM(f.Produced_Qty) AS produced,
    SUM(f.Rejected_Qty) AS rejected,
    ROUND(
        SUM(f.Rejected_Qty) /
        NULLIF(SUM(f.Produced_Qty), 0) * 100,
        2
    ) AS rej_rate_pct
FROM fact_Productions f
JOIN dim_Department d
    ON f.Dept_ID = d.ï»¿Dept_ID
WHERE f.ï»¿Doc_Num IS NOT NULL
GROUP BY d.Dept_Name
ORDER BY rej_rate_pct DESC;

select * from Departmentrejection_rate;









