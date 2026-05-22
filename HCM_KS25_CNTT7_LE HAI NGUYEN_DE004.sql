create database if not exists hackathon_final_db;
use hackathon_final_db;

create table readers (
    reader_id int auto_increment,
    full_name varchar(100) not null,
    email varchar(100) not null unique,
    phone_number varchar(15) not null unique,
    created_at timestamp default current_timestamp,
    constraint pk_readers primary key (reader_id)
);

create table membership_details (
    card_id varchar(10),
    reader_id int not null unique,
    card_rank enum('standard', 'vip') not null,
    expiry_date date not null,
    citizen_id varchar(15) not null unique,
    constraint pk_membership primary key (card_id),
    constraint fk_membership_readers foreign key (reader_id) references readers(reader_id)
);

create table categories (
    category_id int auto_increment,
    category_name varchar(100) not null unique,
    description text not null,
    constraint pk_categories primary key (category_id)
);

create table books (
    book_id int auto_increment,
    title varchar(150) not null unique,
    author varchar(100) not null,
    category_id int,
    price decimal(10, 2) not null,
    stock_quantity int not null,
    constraint pk_books primary key (book_id),
    constraint fk_books_categories foreign key (category_id) references categories(category_id),
    constraint chk_books_price check (price > 0),
    constraint chk_books_stock check (stock_quantity >= 0)
);

create table loan_records (
    loan_id int,
    reader_id int not null,
    book_id int not null,
    borrow_date date not null,
    due_date date not null,
    return_date date null,
    constraint pk_loan_records primary key (loan_id),
    constraint fk_loans_readers foreign key (reader_id) references readers(reader_id),
    constraint fk_loans_books foreign key (book_id) references books(book_id),
    constraint chk_loan_dates check (due_date > borrow_date)
);

insert into readers (reader_id, full_name, email, phone_number, created_at) values
(1, 'nguyen van a', 'anv@gmail.com', '901234567', '2022-01-15'),
(2, 'tran thi b', 'btt@gmail.com', '912345678', '2022-05-20'),
(3, 'le van c', 'cle@yahoo.com', '922334455', '2023-02-10'),
(4, 'pham minh d', 'dpham@hotmail.com', '933445566', '2023-11-05'),
(5, 'hoang anh e', 'ehoang@gmail.com', '944556677', '2023-01-12');

insert into membership_details (card_id, reader_id, card_rank, expiry_date, citizen_id) values
('card-001', 1, 'standard', '2025-01-15', '123456789'),
('card-002', 2, 'vip', '2025-05-20', '234567890'),
('card-003', 3, 'standard', '2024-02-10', '345678901'),
('card-004', 4, 'vip', '2025-11-05', '456789012'),
('card-005', 5, 'standard', '2026-01-12', '567890123');

insert into categories (category_id, category_name, description) values
(1, 'it', 'sách về công nghệ thông tin và lập trình'),
(2, 'kinh te', 'sách kinh doanh, tài chính, khởi nghiệp'),
(3, 'van hoc', 'tiểu thuyết, truyện ngắn, thơ'),
(4, 'ngoai ngu', 'sách học tiếng anh, nhật, hàn'),
(5, 'lich su', 'sách nghiên cứu lịch sử, văn hóa');

insert into books (book_id, title, author, category_id, price, stock_quantity) values
(1, 'clean code', 'robert c. martin', 1, 450000.00, 10),
(2, 'dac nhan tam', 'dale carnegie', 2, 150000.00, 50),
(3, 'harry potter 1', 'j.k. rowling', 3, 250000.00, 5),
(4, 'ielts reading', 'cambridge', 4, 180000.00, 0),
(5, 'dai viet su ky', 'le van huu', 5, 300000.00, 20);

insert into loan_records (loan_id, reader_id, book_id, borrow_date, due_date, return_date) values
(101, 1, 1, '2023-11-15', '2023-11-22', '2023-11-20'),
(102, 2, 2, '2023-12-01', '2023-12-08', '2023-12-05'),
(103, 1, 3, '2024-01-10', '2024-01-17', null),
(104, 3, 4, '2023-05-20', '2023-05-27', null),
(105, 4, 1, '2023-01-18', '2024-01-25', null);

update loan_records lr
join books b on lr.book_id = b.book_id
join categories c on b.category_id = c.category_id
set lr.due_date = date_add(lr.due_date, interval 7 day)
where c.category_name = 'van hoc' and lr.return_date is null;

delete from loan_records
where return_date is not null 
  and borrow_date < '2023-10-01';

select b.book_id, b.title, b.price
from books b
join categories c on b.category_id = c.category_id
where c.category_name = 'it' and b.price > 200000;

select reader_id, full_name, email
from readers
where year(created_at) = 2022 
  and email like '%@gmail.com';

select book_id, title, price, author, stock_quantity
from books
order by price desc
limit 5 offset 2;

select 
    lr.loan_id as 'mã phiếu', 
    r.full_name as 'tên độc giả', 
    b.title as 'tên sách', 
    lr.borrow_date as 'ngày mượn', 
    lr.return_date as 'ngày trả'
from loan_records lr
join readers r on lr.reader_id = r.reader_id
join books b on lr.book_id = b.book_id
where lr.return_date is null;

select c.category_name, sum(b.stock_quantity) as total_stock
from categories c
join books b on c.category_id = b.category_id
group by c.category_id, c.category_name
having total_stock > 10;

select r.full_name
from readers r
join membership_details md on r.reader_id = md.reader_id
where md.card_rank = 'vip'
  and r.reader_id not in (
      select distinct lr.reader_id
      from loan_records lr
      join books b on lr.book_id = b.book_id
      where b.price > 300000
  );

create index idx_loan_dates on loan_records (borrow_date, return_date);

create or replace view vw_overdue_loans as
select 
    lr.loan_id as 'mã phiếu', 
    r.full_name as 'tên độc giả', 
    b.title as 'tên sách', 
    lr.borrow_date as 'ngày mượn', 
    lr.due_date as 'ngày dự kiến trả'
from loan_records lr
join readers r on lr.reader_id = r.reader_id
join books b on lr.book_id = b.book_id
where lr.return_date is null 
  and curdate() > lr.due_date;