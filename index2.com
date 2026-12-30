<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Attendance Management System</title>
  <style>
    * { box-sizing: border-box; font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; }
    body { margin: 0; background: #f4f6f9; color: #1f2937; }
    header { background: #0f172a; color: #fff; padding: 16px 24px; display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 10px; }
    header h1 { margin: 0; font-size: 20px; }
    .container { max-width: 960px; margin: 28px auto; padding: 0 16px; }
    .card { background: #fff; border-radius: 10px; padding: 22px; box-shadow: 0 4px 12px rgba(0,0,0,0.06); margin-bottom: 20px; }
    h2 { margin-top: 0; font-size: 18px; color: #0f172a; }
    label { display: block; margin: 10px 0 4px; font-weight: 600; font-size: 14px; }
    input, select { width: 100%; padding: 10px; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 14px; }
    button { margin-top: 14px; padding: 10px 18px; border: none; border-radius: 6px; font-size: 14px; font-weight: 600; cursor: pointer; background: #2563eb; color: #fff; }
    button:hover { background: #1d4ed8; }
    button.secondary { background: #475569; }
    button.danger { background: #dc2626; }
    button.success { background: #16a34a; }
    .row-actions { display: flex; gap: 10px; flex-wrap: wrap; align-items: center; }
    .tabs { display: flex; gap: 10px; margin-bottom: 16px; }
    .tabs button { margin-top: 0; flex: 1; background: #e2e8f0; color: #0f172a; }
    .tabs button.active { background: #0f172a; color: #fff; }
    .hidden { display: none; }
    .msg { padding: 10px 14px; border-radius: 6px; margin-top: 12px; font-size: 14px; }
    .msg.error { background: #fee2e2; color: #991b1b; }
    .msg.success { background: #dcfce7; color: #166534; }
    .msg.warn { background: #fef3c7; color: #92400e; }
    table { width: 100%; border-collapse: collapse; margin-top: 12px; font-size: 14px; }
    th, td { border: 1px solid #e2e8f0; padding: 9px; text-align: left; }
    th { background: #f1f5f9; }
    .badge { padding: 3px 8px; border-radius: 12px; font-size: 12px; font-weight: 600; background: #dcfce7; color: #166534; }
    .hint { font-size: 12px; color: #64748b; margin-top: 10px; }
    .mode-pill { font-size: 12px; padding: 4px 10px; border-radius: 999px; background: #1e293b; color: #e2e8f0; }
  </style>
</head>
<body>

<header>
  <div class="row-actions">
    <h1>Attendance Management System</h1>
    <span id="modeBadge" class="mode-pill">Local Mode</span>
  </div>
  <div id="userBar" class="hidden">
    <span id="welcomeText" style="margin-right:12px;"></span>
    <button class="danger" style="margin-top:0; padding:6px 12px;" onclick="logout()">Logout</button>
  </div>
</header>

<div class="container">

  <!-- 1. LOGIN & REGISTER VIEW -->
  <div id="loginView" class="card">
    <div class="tabs">
      <button id="tabLogin" class="active" onclick="switchAuthTab('login')">Login</button>
      <button id="tabRegister" onclick="switchAuthTab('register')">Create Account</button>
    </div>

    <div id="loginForm">
      <h2>Login</h2>
      <label for="roleSelect">Select Role</label>
      <select id="roleSelect">
        <option value="student">Student</option>
        <option value="lecturer">Lecturer</option>
      </select>

      <label for="emailInput">Email / Registration No</label>
      <input type="text" id="emailInput" placeholder="e.g. ali@uni.ac.tz or BIT/2026/001" />

      <label for="passInput">Password (Default: 1234)</label>
      <input type="password" id="passInput" value="1234" placeholder="Enter password" />

      <button onclick="login()">Login</button>
      <div id="loginMsg"></div>
    </div>

    <div id="registerForm" class="hidden">
      <h2>Register Student or Lecturer</h2>
      <label for="regRole">Role</label>
      <select id="regRole" onchange="toggleRegFields()">
        <option value="student">Student</option>
        <option value="lecturer">Lecturer</option>
      </select>

      <label for="regName">Real Full Name</label>
      <input type="text" id="regName" placeholder="e.g. Ali Amiri Ali" />

      <label for="regEmail">Email</label>
      <input type="email" id="regEmail" placeholder="e.g. ali@uni.ac.tz" />

      <div id="regNoGroup">
        <label for="regNo">Registration No</label>
        <input type="text" id="regNo" placeholder="e.g. BIT/2026/001" />
      </div>

      <label for="regPass">Password (Default: 1234)</label>
      <input type="text" id="regPass" value="1234" />

      <button class="success" onclick="registerUser()">Save Account</button>
      <div id="regMsg"></div>
    </div>

    <div class="hint">
      Default password is <code>1234</code>. Connect Supabase keys in script for multi-device lecturer reports.
    </div>
  </div>

  <!-- 2. LECTURER DASHBOARD -->
  <div id="lecturerView" class="hidden">
    <div class="card">
      <h2>Create / Open Attendance Session</h2>
      <label for="lecCourse">Select Course</label>
      <select id="lecCourse"></select>

      <label for="sessionDate">Session Date</label>
      <input type="date" id="sessionDate" />

      <button class="success" onclick="openSession()">Open Attendance Session</button>
      <div id="lecSessionMsg"></div>
    </div>

    <div class="card">
      <div class="row-actions" style="justify-content:space-between;">
        <h2 style="margin:0;">Attendance Report (Auto-Refresh Every 5s)</h2>
        <button class="secondary" style="margin-top:0;" onclick="renderReport()">Refresh Now</button>
      </div>
      <label for="reportSession">Filter by Session</label>
      <select id="reportSession" onchange="renderReport()"></select>
      <div id="reportSummary" class="hint"></div>
      <table>
        <thead>
          <tr>
            <th>Student Name</th>
            <th>Reg No</th>
            <th>Device</th>
            <th>Time</th>
            <th>Status</th>
          </tr>
        </thead>
        <tbody id="reportTableBody"></tbody>
      </table>
    </div>
  </div>

  <!-- 3. STUDENT DASHBOARD -->
  <div id="studentView" class="hidden">
    <div class="card">
      <h2>Select Course &amp; Device Check</h2>
      <label for="stuCourse">Select Course</label>
      <select id="stuCourse" onchange="updateDeviceAndSessionInfo()"></select>

      <label for="deviceSelect">Your Device</label>
      <select id="deviceSelect" onchange="updateDeviceAndSessionInfo()">
        <option value="Supported">Android / iPhone / Windows PC (Supported)</option>
        <option value="Unsupported">Legacy Browser / Unsupported Device</option>
      </select>

      <div id="sessionStatusBox"></div>
      <div id="deviceStatusBox"></div>

      <button id="signBtn" onclick="signAttendance()">Sign Attendance</button>
      <div id="stuMsg"></div>
    </div>
  </div>

</div>

<script>
  const DEFAULT_PASSWORD = "1234";
  // Weka funguo zako za Supabase hapa chini ili watu wote watumie database moja
  const SUPABASE_URL = "https://YOUR_PROJECT_ID.supabase.co";
  const SUPABASE_ANON_KEY = "YOUR_SUPABASE_ANON_KEY";

  const USE_CLOUD =
    !SUPABASE_URL.includes("YOUR_PROJECT_ID") &&
    !SUPABASE_ANON_KEY.includes("YOUR_SUPABASE_ANON_KEY");

  document.getElementById("modeBadge").textContent = USE_CLOUD ? "Cloud DB (Shared)" : "Local Mode";

  const fallbackCourses = [
    { course_id: 1, course_code: "CS230", course_name: "Systems Analysis and Design" },
    { course_id: 2, course_code: "SE7232", course_name: "Educational Test Construction" }
  ];

  function getLocalDB() {
    const raw = localStorage.getItem("ams_db_v3");
    if (!raw) {
      const init = { lecturers: [], students: [], courses: fallbackCourses, sessions: [], records: [] };
      localStorage.setItem("ams_db_v3", JSON.stringify(init));
      return init;
    }
    return JSON.parse(raw);
  }

  function saveLocalDB(db) {
    localStorage.setItem("ams_db_v3", JSON.stringify(db));
  }

  async function sb(path, { method = "GET", body = null } = {}) {
    const res = await fetch(`${SUPABASE_URL}/rest/v1/${path}`, {
      method,
      headers: {
        apikey: SUPABASE_ANON_KEY,
        Authorization: `Bearer ${SUPABASE_ANON_KEY}`,
        "Content-Type": "application/json",
        Prefer: "return=representation"
      },
      body: body ? JSON.stringify(body) : null
    });
    if (!res.ok) {
      const txt = await res.text();
      throw new Error(txt || `HTTP ${res.status}`);
    }
    return res.json();
  }

  let currentUser = null;
  let currentRole = null;
  let reportTimer = null;

  document.getElementById("sessionDate").valueAsDate = new Date();

  function switchAuthTab(tab) {
    const isLogin = tab === "login";
    document.getElementById("tabLogin").classList.toggle("active", isLogin);
    document.getElementById("tabRegister").classList.toggle("active", !isLogin);
    document.getElementById("loginForm").classList.toggle("hidden", !isLogin);
    document.getElementById("registerForm").classList.toggle("hidden", isLogin);
    document.getElementById("loginMsg").innerHTML = "";
    document.getElementById("regMsg").innerHTML = "";
  }

  function toggleRegFields() {
    const role = document.getElementById("regRole").value;
    document.getElementById("regNoGroup").classList.toggle("hidden", role !== "student");
  }

  async function registerUser() {
    const role = document.getElementById("regRole").value;
    const fullName = document.getElementById("regName").value.trim();
    const email = document.getElementById("regEmail").value.trim().toLowerCase();
    const regNo = document.getElementById("regNo").value.trim();
    const password = document.getElementById("regPass").value.trim() || DEFAULT_PASSWORD;
    const msg = document.getElementById("regMsg");

    if (!fullName || !email || (role === "student" && !regNo)) {
      msg.innerHTML = `<div class="msg error">Please fill in all required fields.</div>`;
      return;
    }

    try {
      if (USE_CLOUD) {
        if (role === "lecturer") {
          await sb("lecturers", { method: "POST", body: { full_name: fullName, email, password } });
        } else {
          await sb("students", { method: "POST", body: { full_name: fullName, registration_no: regNo, email, password } });
        }
      } else {
        const db = getLocalDB();
        if (role === "lecturer") {
          if (db.lecturers.some(l => l.email === email)) throw new Error("Email already exists.");
          db.lecturers.push({ lecturer_id: Date.now(), full_name: fullName, email, password });
        } else {
          if (db.students.some(s => s.email === email || s.registration_no.toLowerCase() === regNo.toLowerCase())) {
            throw new Error("Student already exists.");
          }
          db.students.push({ student_id: Date.now(), full_name: fullName, registration_no: regNo, email, password });
        }
        saveLocalDB(db);
      }

      msg.innerHTML = `<div class="msg success">Account created! Login with password <strong>${password}</strong>.</div>`;
      document.getElementById("roleSelect").value = role;
      document.getElementById("emailInput").value = email;
      document.getElementById("passInput").value = password;
      switchAuthTab("login");
    } catch (e) {
      msg.innerHTML = `<div class="msg error">Registration failed: ${e.message}</div>`;
    }
  }

  async function login() {
    const role = document.getElementById("roleSelect").value;
    const identifier = document.getElementById("emailInput").value.trim().toLowerCase();
    const pass = document.getElementById("passInput").value || DEFAULT_PASSWORD;
    const msg = document.getElementById("loginMsg");
    msg.innerHTML = "";

    let user = null;
    try {
      if (USE_CLOUD) {
        if (role === "lecturer") {
          const rows = await sb(`lecturers?email=eq.${encodeURIComponent(identifier)}&password=eq.${encodeURIComponent(pass)}&limit=1`);
          user = rows[0] || null;
        } else {
          const rows = await sb(`students?or=(email.eq.${encodeURIComponent(identifier)},registration_no.ilike.${encodeURIComponent(identifier)})&password=eq.${encodeURIComponent(pass)}&limit=1`);
          user = rows[0] || null;
        }
      } else {
        const db = getLocalDB();
        user = role === "lecturer"
          ? db.lecturers.find(l => l.email === identifier && l.password === pass)
          : db.students.find(s => (s.email === identifier || s.registration_no.toLowerCase() === identifier) && s.password === pass);
      }
    } catch (e) {
      msg.innerHTML = `<div class="msg error">Connection error: ${e.message}</div>`;
      return;
    }

    if (!user) {
      msg.innerHTML = `<div class="msg error">Login failed! Check your account or create one first.</div>`;
      return;
    }

    currentUser = user;
    currentRole = role;
    document.getElementById("loginView").classList.add("hidden");
    document.getElementById("userBar").classList.remove("hidden");
    document.getElementById("welcomeText").textContent = `${user.full_name} (${role.toUpperCase()})`;

    if (role === "lecturer") {
      document.getElementById("lecturerView").classList.remove("hidden");
      await loadLecturerDashboard();
      reportTimer = setInterval(renderReport, 5000);
    } else {
      document.getElementById("studentView").classList.remove("hidden");
      await loadStudentDashboard();
    }
  }

  function logout() {
    clearInterval(reportTimer);
    currentUser = null;
    currentRole = null;
    document.getElementById("loginView").classList.remove("hidden");
    document.getElementById("userBar").classList.add("hidden");
    document.getElementById("lecturerView").classList.add("hidden");
    document.getElementById("studentView").classList.add("hidden");
    document.getElementById("passInput").value = DEFAULT_PASSWORD;
  }

  async function fetchCourses() {
    if (!USE_CLOUD) return getLocalDB().courses;
    const rows = await sb("courses?order=course_id.asc");
    return rows.length ? rows : fallbackCourses;
  }

  async function loadLecturerDashboard() {
    const courses = await fetchCourses();
    document.getElementById("lecCourse").innerHTML =
      courses.map(c => `<option value="${c.course_id}">${c.course_code} - ${c.course_name}</option>`).join("");
    await refreshReportSessions();
  }

  async function openSession() {
    const courseId = parseInt(document.getElementById("lecCourse").value, 10);
    const date = document.getElementById("sessionDate").value;
    const msg = document.getElementById("lecSessionMsg");
    if (!date) return;

    try {
      if (USE_CLOUD) {
        await sb("attendance_sessions", {
          method: "POST",
          body: { course_id: courseId, lecturer_id: currentUser.lecturer_id, session_date: date, active: true }
        });
      } else {
        const db = getLocalDB();
        db.sessions.push({ session_id: Date.now(), course_id: courseId, lecturer_id: currentUser.lecturer_id, session_date: date, active: true });
        saveLocalDB(db);
      }
      msg.innerHTML = `<div class="msg success">Session opened for ${date}. Students can sign now.</div>`;
      await refreshReportSessions();
    } catch (e) {
      msg.innerHTML = `<div class="msg error">Failed to open session: ${e.message}</div>`;
    }
  }

  async function refreshReportSessions() {
    const courses = await fetchCourses();
    const sessions = USE_CLOUD
      ? await sb("attendance_sessions?order=session_id.desc")
      : [...getLocalDB().sessions].reverse();

    const sel = document.getElementById("reportSession");
    if (!sessions.length) {
      sel.innerHTML = `<option value="">No sessions created yet</option>`;
      document.getElementById("reportSummary").textContent = "";
      document.getElementById("reportTableBody").innerHTML = `<tr><td colspan="5">No records yet.</td></tr>`;
      return;
    }

    sel.innerHTML = sessions.map(s => {
      const c = courses.find(x => x.course_id === s.course_id);
      return `<option value="${s.session_id}">${c ? c.course_code : "Course"} - ${s.session_date}</option>`;
    }).join("");
    await renderReport();
  }

  async function renderReport() {
    const sessionId = parseInt(document.getElementById("reportSession").value, 10);
    const tbody = document.getElementById("reportTableBody");
    const summary = document.getElementById("reportSummary");
    if (!sessionId) return;

    let rows = [];
    if (USE_CLOUD) {
      const records = await sb(`attendance_records?session_id=eq.${sessionId}&order=attendance_id.desc`);
      const students = await sb("students?select=student_id,full_name,registration_no");
      const map = Object.fromEntries(students.map(s => [s.student_id, s]));
      rows = records.map(r => ({ ...r, student: map[r.student_id] }));
    } else {
      const db = getLocalDB();
      rows = db.records
        .filter(r => r.session_id === sessionId)
        .map(r => ({ ...r, student: db.students.find(s => s.student_id === r.student_id) }));
    }

    summary.textContent = `Total Present: ${rows.length} student(s)`;
    if (!rows.length) {
      tbody.innerHTML = `<tr><td colspan="5">No students have signed this session yet.</td></tr>`;
      return;
    }

    tbody.innerHTML = rows.map(r => `
      <tr>
        <td>${r.student ? r.student.full_name : r.student_id}</td>
        <td>${r.student ? r.student.registration_no : ""}</td>
        <td>${r.device_name}</td>
        <td>${r.attendance_time}</td>
        <td><span class="badge">${r.attendance_status}</span></td>
      </tr>
    `).join("");
  }

  async function loadStudentDashboard() {
    const courses = await fetchCourses();
    document.getElementById("stuCourse").innerHTML =
      courses.map(c => `<option value="${c.course_id}">${c.course_code} - ${c.course_name}</option>`).join("");
    await updateDeviceAndSessionInfo();
  }

  async function getActiveSession(courseId) {
    if (USE_CLOUD) {
      const rows = await sb(`attendance_sessions?course_id=eq.${courseId}&active=eq.true&order=session_id.desc&limit=1`);
      return rows[0] || null;
    }
    return [...getLocalDB().sessions].reverse().find(s => s.course_id === courseId && s.active) || null;
  }

  async function updateDeviceAndSessionInfo() {
    const courseId = parseInt(document.getElementById("stuCourse").value, 10);
    const deviceStatus = document.getElementById("deviceSelect").value;
    const sessionBox = document.getElementById("sessionStatusBox");
    const deviceBox = document.getElementById("deviceStatusBox");
    document.getElementById("stuMsg").innerHTML = "";

    const active = await getActiveSession(courseId);
    sessionBox.innerHTML = active
      ? `<div class="msg success">Active Session: <strong>${active.session_date}</strong></div>`
      : `<div class="msg warn">No active session for this course yet.</div>`;

    deviceBox.innerHTML = deviceStatus === "Supported"
      ? `<div class="msg success">Device Status: Supported</div>`
      : `<div class="msg error">Device not supported! Use another device.</div>`;
  }

  async function signAttendance() {
    const courseId = parseInt(document.getElementById("stuCourse").value, 10);
    const deviceStatus = document.getElementById("deviceSelect").value;
    const stuMsg = document.getElementById("stuMsg");

    if (deviceStatus !== "Supported") {
      stuMsg.innerHTML = `<div class="msg error">Cannot sign: Device not supported.</div>`;
      return;
    }

    const active = await getActiveSession(courseId);
    if (!active) {
      stuMsg.innerHTML = `<div class="msg warn">No open session for this course yet.</div>`;
      return;
    }

    const nowTime = new Date().toLocaleTimeString();

    try {
      if (USE_CLOUD) {
        const dup = await sb(`attendance_records?session_id=eq.${active.session_id}&student_id=eq.${currentUser.student_id}&limit=1`);
        if (dup.length) {
          stuMsg.innerHTML = `<div class="msg warn">Already signed! Duplicate attendance is not allowed.</div>`;
          return;
        }
        await sb("attendance_records", {
          method: "POST",
          body: {
            student_id: currentUser.student_id,
            session_id: active.session_id,
            device_name: navigator.userAgent.slice(0, 45),
            attendance_time: nowTime,
            attendance_status: "Present"
          }
        });
      } else {
        const db = getLocalDB();
        if (db.records.some(r => r.session_id === active.session_id && r.student_id === currentUser.student_id)) {
          stuMsg.innerHTML = `<div class="msg warn">Already signed! Duplicate attendance is not allowed.</div>`;
          return;
        }
        db.records.push({
          attendance_id: Date.now(),
          student_id: currentUser.student_id,
          session_id: active.session_id,
          device_name: "Browser (Local)",
          attendance_time: nowTime,
          attendance_status: "Present"
        });
        saveLocalDB(db);
      }

      stuMsg.innerHTML = `<div class="msg success">Attendance confirmed at ${nowTime}! Lecturer can now see it.</div>`;
    } catch (e) {
      stuMsg.innerHTML = `<div class="msg error">Could not save attendance: ${e.message}</div>`;
    }
  }
</script>

</body>
</html>
