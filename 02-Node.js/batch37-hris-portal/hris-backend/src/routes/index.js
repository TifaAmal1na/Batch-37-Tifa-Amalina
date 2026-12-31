// src/routes/index.js
// sebagai router utama aplikasi yang menghubungkan URL API dengan masing-masing modul.
const router = require('express').Router();

// SUPER_ADMIN saja
router.use("/roles", require("../modules/role"));

router.get('/health', (req, res) => res.json({ status: 'ok' }));
router.use('/auth/oauth', require('../modules/oauth')); 
router.use('/auth', require('../modules/auth'));
router.use('/region', require('../modules/region'));
router.use('/department', require('../modules/department'));
router.use('/employee', require('../modules/employee'));

module.exports = router;
