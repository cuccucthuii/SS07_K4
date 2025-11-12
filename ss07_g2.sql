CREATE TABLE customer (
          customer_id SERIAL PRIMARY KEY,
          full_name VARCHAR(100),
          region VARCHAR(50)
);

CREATE TABLE orders (
        order_id SERIAL PRIMARY KEY,
        customer_id INT REFERENCES customer(customer_id),
        total_amount DECIMAL(10, 2),
        order_date DATE,
        status VARCHAR(20)
);

CREATE TABLE product (
         product_id SERIAL PRIMARY KEY,
         name VARCHAR(100),
         price DECIMAL(10, 2),
         category VARCHAR(50)
);

CREATE TABLE order_detail (
          order_id INT REFERENCES orders(order_id),
          product_id INT REFERENCES product(product_id),
          quantity INT,
          FOREIGN KEY (order_id) REFERENCES orders(order_id),
          FOREIGN KEY (product_id) REFERENCES product(product_id),
          PRIMARY KEY (order_id, product_id)
);

INSERT INTO customer (full_name, region) VALUES
     ('Nguyễn Văn Khải', 'Miền Bắc'),
     ('Trần Thị Loan', 'Miền Nam'),
     ('Lê Minh Trung', 'Miền Trung'),
     ('Phạm Quỳnh Anh', 'Miền Nam'),
     ('Vũ Đức Tài', 'Miền Bắc');

INSERT INTO product (name, price, category) VALUES
    ('Laptop Gaming X', 25000000.00, 'Thiết Bị Điện Tử'),
    ('Chuột Quang Không Dây', 350000.00, 'Phụ Kiện'),
    ('Sách Phát Triển Bản Thân', 120000.50, 'Sách'),
    ('Áo Thun Cotton', 199000.00, 'Thời Trang'),
    ('Bàn Phím Cơ', 999000.00, 'Phụ Kiện');

INSERT INTO orders (customer_id, total_amount, order_date, status) VALUES
   (1, 25350000.00, '2025-11-08', 'Hoàn thành'),
   (2, 199000.00, '2025-11-09', 'Đang giao hàng'),
   (3, 120000.50, '2025-11-09', 'Hoàn thành'),
   (4, 999000.00, '2025-11-10', 'Đã hủy'),
   (5, 4000000.00, '2025-11-10', 'Đang xử lý');

INSERT INTO order_detail (order_id, product_id, quantity) VALUES
      (1, 1, 1),
      (1, 2, 1),
      (2, 4, 1),
      (3, 3, 1),
      (4, 5, 1);

-- Tạo View tổng hợp doanh thu theo khu vực:
create view vw_revenue_by_region as
    select c.region, sum(o.total_amount) as total_revenue
        from customer c
join orders o on c.customer_id = o.customer_id
group by c.region;
-- Viết truy vấn xem top 3 khu vực có doanh thu cao nhất
select * from vw_revenue_by_region
order by total_revenue desc
limit 3;

-- Tạo View chi tiết đơn hàng có thể cập nhật được:
    create or replace view vw_order_update_status as
    select order_id, total_amount, order_date, status
        from orders
    where status = 'Đang xử lý';

-- Cập nhật status của đơn hàng thông qua View này
    select * from vw_order_update_status;

    update vw_order_update_status
    set status = 'Hoàn thành'
    where order_id = 5;

-- Kiểm tra hành vi khi vi phạm điều kiện WITH CHECK OPTION
    create or replace view vw_order_update_status as
    select order_id, total_amount, order_date, status
    from orders
    where status = 'Đang xử lý'
    WIth check option ;

    update vw_order_update_status
    set status = 'Hoàn thành'
    where order_id = 5;

-- Lỗi vì WITH CHECK OPTION


-- Tạo View phức hợp (Nested View):
-- Từ v_revenue_by_region, tạo View mới v_revenue_above_avg
-- chỉ hiển thị khu vực có doanh thu > trung bình toàn quốc
    create or replace view v_revenue_above_avg as
    select region, total_revenue
        from vw_revenue_by_region
    where total_revenue > (
        select avg(total_revenue)
        from vw_revenue_by_region
        );