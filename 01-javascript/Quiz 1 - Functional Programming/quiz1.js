
const EMPLOYEE_STATUS = ['ACTIVE', 'INACTIVE', 'TERMINATED'];
const EMPLOYMENT_TYPE = ['PERMANENT', 'CONTRACT', 'TEMPORARY'];

let employees = [];

let nextId= 1;

function insertEmployee(input){
    const {
        firstName, 
        lastName, 
        email, 
        phoneNumber, 
        hireDate, 
        salary, 
        employmentStatus = 'ACTIVE', 
        employmentType = 'PERMANENT', 
        departmentId, 
        managerId} = input;

    // CONSTRAINT NOT NULL
    if (!firstName) throw new Error('First name is required');
    if (!lastName) throw new Error('Last name is required');
    if (!email) throw new Error('Email is required');
    if (!phoneNumber) throw new Error('Phone number is required');
    if (!hireDate) throw new Error('Hire date is required');

    // CONSQTRAINT UNIQUE
    if (employees.some((e) => e.email === email))
        throw new Error (`Employee with email ${email} already exists`);

    // CONSTRAINT CHECK
    if (!EMPLOYEE_STATUS.includes(employmentStatus))
        throw new Error(`Employment status must be one of ${EMPLOYEE_STATUS.join(', ')}`);

    if (!EMPLOYMENT_TYPE.includes(employmentType))
        throw new Error(`Employment type must be one of ${EMPLOYMENT_TYPE.join(', ')}`);

    if (typeof salary !== 'number' || salary <= 0) {
        throw new Error('Salary must be more than zero');
    }

    const now = new Date();
    const row = {
        employeeId: nextId++,
        firstName,
        lastName,
        email,
        phoneNumber,
        hireDate,
        salary,
        employmentStatus,
        employmentType,
        departmentId,
        managerId,
        createdAt: now,
        updatedAt: now,
    }
    employees.push(row);
    return row;
}

try {

    insertEmployee({
        firstName: 'Steven',
        lastName: 'King',
        email: 'steven.king@acme.us',
        phoneNumber: '515.123.4567',
        hireDate: new Date('1987-06-17'),
        salary: 24000.00,
        employmentStatus: 'ACTIVE',
        employmentType: 'PERMANENT',
        departmentId: null,
        managerId: null
    }
    );

    insertEmployee({
        firstName: 'Neena',
        lastName: 'Kochhar',
        email: 'neena.kochhar@acme.us',
        phoneNumber: '515.123.4568',
        hireDate: new Date('1989-09-21'),
        salary: 17000.00,
        employmentStatus: 'ACTIVE',
        employmentType: 'PERMANENT',
        departmentId: null,
        managerId: null
    }
    );
    
    insertEmployee({   
        firstName: 'Lex',
        lastName: 'De Haan',
        email: 'lex.dehaan@acme.us',
        phoneNumber: '515.123.4569',
        hireDate: new Date('1993-01-13'),
        salary: 17000.00,
        employmentStatus: 'ACTIVE',
        employmentType: 'PERMANENT',
        departmentId: null,
        managerId: null
    }
    );

    insertEmployee({
        firstName: 'Alexander',
        lastName: 'Hunold',
        email: 'alexander.hunold@acme.us',
        phoneNumber: '590.423.4567',
        hireDate: new Date('1990-01-03'),
        salary: 9000.00,
        employmentStatus: 'ACTIVE',
        employmentType: 'PERMANENT',
        departmentId: null,
        managerId: null
    }
    );

    insertEmployee({
        firstName: 'Bruce',
        lastName: 'Ernst',
        email: 'bruce.ernst@acme.us',
        phoneNumber: '590.423.4568',
        hireDate: new Date('1991-05-21'),
        salary: 6000.00,
        employmentStatus: 'ACTIVE',
        employmentType: 'PERMANENT',
        departmentId: null,
        managerId: null
    }
    );

    insertEmployee({
        firstName: 'David',
        lastName: 'Austin',
        email: 'david.austin@acme.us',
        phoneNumber: '590.423.4569',
        hireDate: new Date('1997-06-25'),
        salary: 4800.00,
        employmentStatus: 'ACTIVE',
        employmentType: 'PERMANENT',
        departmentId: null,
        managerId: null
    }
    );

    insertEmployee({
        firstName: 'Valli',
        lastName: 'Pataballa',
        email: 'valli.pataballa@acme.us',
        phoneNumber: '590.423.4560',
        hireDate: new Date('1998-02-05'),
        salary: 4800.00,
        employmentStatus: 'ACTIVE',
        employmentType: 'PERMANENT',
        departmentId: null,
        managerId: null
    }
    );

    insertEmployee({
        firstName: 'Diana',
        lastName: 'Lorentz',
        email: 'diana.lorentz@acme.us',
        phoneNumber: '590.423.5567',
        hireDate: new Date('1999-02-07'),
        salary: 4200.00,
        employmentStatus: 'ACTIVE',
        employmentType: 'PERMANENT',
        departmentId: null,
        managerId: null
    }
    );

    insertEmployee({
        firstName: 'Nancy',
        lastName: 'Greenberg',
        email: 'nancy.greenberg@acme.us',
        phoneNumber: '515.124.4569',
        hireDate: new Date('1994-08-17'),
        salary: 12000.00,
        employmentStatus: 'ACTIVE',
        employmentType: 'PERMANENT',
        departmentId: null,
        managerId: null
    }
    );

    insertEmployee({
        firstName: 'Daniel',
        lastName: 'Faviet',
        email: 'daniel.faviet@acme.us',
        phoneNumber: '515.124.4169',
        hireDate: new Date('1994-08-16'),
        salary: 9000.00,
        employmentStatus: 'ACTIVE',
        employmentType: 'PERMANENT',
        departmentId: null,
        managerId: null
    }
    );

    insertEmployee({
        firstName: 'John',
        lastName: 'Chen',
        email: 'john.chen@acme.us',
        phoneNumber: '515.124.4269',
        hireDate: new Date('1997-09-28'),
        salary: 8200.00,
        employmentStatus: 'ACTIVE',
        employmentType: 'PERMANENT',
        departmentId: null,
        managerId: null
    }
    );

    insertEmployee({
        firstName: 'Ismael',
        lastName: 'Sciarra',
        email: 'ismael.sciarra@acme.us',
        phoneNumber: '515.124.4369',
        hireDate: new Date('1997-09-30'),
        salary: 7700.00,
        employmentStatus: 'ACTIVE',
        employmentType: 'PERMANENT',
        departmentId: null,
        managerId: null
    }
    );

    insertEmployee({
        firstName: 'Jose Manuel',
        lastName: 'Urman',
        email: 'jose.manuel.urman@acme.us',
        phoneNumber: '515.124.4469',
        hireDate: new Date('1998-03-07'),
        salary: 7800.00,
        employmentStatus: 'ACTIVE',
        employmentType: 'PERMANENT',
        departmentId: null,
        managerId: null
    }
    );
} catch (err){
    console.log(err.message)    
} 

console.log(employees)
console.log('-'.repeat(50));


//1 SELECT first_name || ' ' || last_name AS full_name, email, salary FROM employees;
const emp1 = employees.map((e) => ({
    fullName: `${e.firstName} ${e.lastName}`. trim(),
    email: e.email,
    salary: e.salary
}));
console.log(emp1);
console.log('-'.repeat(50));

//2 SELECT * FROM employees WHERE salary > 120000;
const salaryGreater = employees.filter((e) => e.salary > 120000);
console.log(salaryGreater); // hasil array kosong
console.log('-'.repeat(50));


//3 SELECT * FROM employees WHERE department_id = 2 AND employment_status = 'ACTIVE' AND salary BETWEEN 140000 AND 160000;
const filteredEmployees = employees.filter((e) => e.departmentId === 2 
&& e.employmentStatus === 'ACTIVE' 
&& e.salary >= 140000 
&& e.salary <= 160000);
console.log(filteredEmployees);
console.log('-'.repeat(50));


//4 SELECT * FROM employees WHERE manager_id IS NULL;
const employeesWithoutManager = employees.filter((e) => e.managerId === null);
console.log(employeesWithoutManager);
console.log('-'.repeat(50));


//5 SELECT * FROM employees ORDER BY salary DESC, last_name ASC;
const employeeSortBy = employees.toSorted((a,b) => 
b.salary - a.salary || 
a.lastName.localeCompare(b.lastName));
console.table(employeeSortBy,['lastName','salary']);
console.log('-'.repeat(50));


//6 SELECT * FROM employees ORDER BY employee_id LIMIT 3 OFFSET 3;
const employeeLimitOffset = employees.toSorted((a,b) => a.employeeId - b.employeeId).slice(3,6);
console.log(employeeLimitOffset);
console.log('-'.repeat(50));


//7 SELECT MAX(salary) FROM employees; 
const maxSalary = Math.max(...employees.map((e)=>e.salary));
console.log(maxSalary);

// SELECT * FROM employees WHERE salary = (SELECT MAX(salary) FROM employees);
const employeewithMaxSalary = employees.filter((e) => e.salary === maxSalary);
console.log(employeewithMaxSalary);
console.log('-'.repeat(50));


//8 SELECT COUNT(*), SUM(salary), AVG(salary) FROM employees WHERE employment_status = 'ACTIVE';
const employeeCompany = employees.filter((e) => e.employmentStatus === 'ACTIVE');
const countActiveEmployees = employeeCompany.length;
const sumActiveSalaries = employeeCompany.reduce((total, e) => total + e.salary, 0);
const avgActiveSalaries = countActiveEmployees > 0 ? sumActiveSalaries / countActiveEmployees : 0;

console.log({
    countActiveEmployees,
    sumActiveSalaries,
    avgActiveSalaries
});
console.log('-'.repeat(50));

