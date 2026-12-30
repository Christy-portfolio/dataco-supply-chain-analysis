select count (*) from dbo.DataCoSupplyChainDataset;

--1. Count rows in the backup table--
select count (*) from dbo.DataCoSupplyChainDataset;

--2. Create thw working copy (orders_clean)
select * into dbo.orders_clean from dbo.DataCoSupplyChainDataset;

--3. Drop columns not needed
Alter table dbo.orders_clean 
drop column Customer_Email, Customer_Password, Product_Description, Product_Image, Order_Zipcode;

--4. Check for duplicate rows
Select Order_Item_Id, Count (*) As times
from dbo.orders_clean
Group by Order_Item_Id
Having Count (*) > 1;

--5. List column data types
Select Column_Name, Data_Type
from InfOrmation_schema.columns
where Table_Name = 'orders_clean';

--6.  Convert days and late delivery risk to whole numbers
alter table dbo.orders_clean alter column Days_for_shipping_real int;
alter table dbo.orders_clean alter column Days_for_shipment_scheduled int;
alter table dbo.orders_clean alter column Late_delivery_risk int;

--7. Convert quantity, benefit and profit to numbers
alter table dbo.orders_clean alter column Order_Item_Quantity int;
alter table dbo.orders_clean alter column Benefit_per_order decimal (18,2);
alter table dbo.orders_clean alter column Order_Profit_Per_Order decimal (18, 2);
alter table dbo.orders_clean alter column Order_Item_Profit_Ratio decimal (18, 4);

--8. List columns still stored in text
Select column_name, data_type
from information_schema.columns
where table_name = 'orders_clean'
and data_type = 'nvarchar';

--9. Convert ID columns to whole numbers
alter table dbo.orders_clean alter column Department_Id int;
alter table dbo.orders_clean alter column Order_Customer_Id int;
alter table dbo.orders_clean alter column Order_Id int;
alter table dbo.orders_clean alter column Order_Item_Cardprod_Id int;
alter table dbo.orders_clean alter column Order_Item_Id int;
alter table dbo.orders_clean alter column Product_Status int;

--10. Find date, price and discount columns
select column_name, data_type
from information_schema.columns
where table_name = 'orders_clean'
and (column_name like '%date%' or column_name like '%discount%'
or column_name like '%price%' or column_name like '%itude%' or column_name like '%zip%');

--11. Convert discount columns to decimals
alter table dbo.orders_clean alter column Order_Item_Discount decimal (18, 2);
alter table dbo.orders_clean alter column Order_Item_Discount_Rate decimal (18,2);

--12. Trim extra spacesin text columns
update dbo.orders_clean
set Category_Name = trim(Category_Name),
    Customer_Street = trim (Customer_Street),
    Department_Name = trim (Department_Name),
    Order_Region = trim(Order_Region),
    Product_Name = trim(Product_Name);

--13. Fill missing last names with Unknown
    update dbo.orders_clean
    set Customer_Lname = 'Unknown'
    where Customer_Lname is null;

    --14. Change EE. UU. to United States
  update dbo.orders_clean
  set Customer_Country = 'United States'
  where Customer_Country = 'EE. UU.';

--15. View rows with a zipcode in the State column
select Customer_City, Customer_State, Customer_Zipcode, Customer_Country
  from dbo.orders_clean 
  where Customer_State in ('95758', '91732');

--16. Fix the 3 shifted rows
  update dbo.orders_clean
  set Customer_Zipcode = cast(Customer_State as int),
      Customer_State = Customer_City,
      Customer_City = 'Unknown'
  where Customer_State in ('95758', '91732');

--17. Check Order_Country spelling
  select distinct Order_Country 
  from dbo.orders_clean 
  order by Order_Country;

--18. Final row count (should be 180519)
  select count (*) from dbo.orders_clean;




