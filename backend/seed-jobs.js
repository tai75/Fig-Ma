const mysql = require('mysql2/promise');

async function seedJobs() {
    const connection = await mysql.createConnection({
        host: 'localhost',
        user: 'root',
        password: '2004',
        database: 'app_dart'
    });

    const jobs = [
        ['Java Developer', 'FPT Software', 'Ho Chi Minh City', 1500, 2500, 'Mid Level', 2],
        ['Python Data Scientist', 'Viettel Digital', 'Hanoi', 2000, 3500, 'Senior', 2],
        ['Frontend React Developer', 'Tiki', 'Ho Chi Minh City', 1800, 2800, 'Junior', 2],
        ['DevOps Engineer', 'Momo', 'Hanoi', 2500, 4000, 'Senior', 2],
        ['Mobile iOS Developer', 'VNG', 'Ho Chi Minh City', 2000, 3200, 'Mid Level', 2],
        ['Cloud Architect', 'CMC Global', 'Ho Chi Minh City', 3000, 5000, 'Senior', 2],
        ['QA Tester', 'SPTechlab', 'Da Nang', 1200, 1800, 'Junior', 2],
        ['Golang Backend Engineer', 'Haravan', 'Ho Chi Minh City', 2200, 3500, 'Mid Level', 2],
        ['AI/ML Engineer', 'Zalo', 'Hanoi', 2800, 4500, 'Senior', 2],
        ['UI/UX Designer', 'Sapo', 'Ho Chi Minh City', 1500, 2200, 'Mid Level', 1]
    ];

    for (const job of jobs) {
        const [title, company, location, salaryMin, salaryMax, level, categoryId] = job;
        await connection.execute(
            'INSERT INTO jobs (title, company_name, location, salary_min, salary_max, level_name, category_id, published_at, is_active) VALUES (?, ?, ?, ?, ?, ?, ?, NOW(), 1)',
            [title, company, location, salaryMin, salaryMax, level, categoryId]
        );
    }

    const [rows] = await connection.execute('SELECT COUNT(*) as count FROM jobs');
    console.log(`✅ Database seeded successfully! Total jobs: ${rows[0].count}`);
    
    await connection.end();
}

seedJobs().catch(err => {
    console.error('Error seeding jobs:', err);
    process.exit(1);
});
