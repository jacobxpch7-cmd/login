import React, { useState, useEffect, useMemo } from 'react';
import { initializeApp } from 'firebase/app';
import { getAuth, signInAnonymously, onAuthStateChanged, signInWithCustomToken } from 'firebase/auth';
import { getFirestore, collection, addDoc, onSnapshot, query, orderBy } from 'firebase/firestore';

/**
 * 鳳山區福誠國小專用 - 資訊課練習系統
 * 老師您好：
 * 1. 請確保將此檔案上傳至 GitHub 時，檔案名稱維持 .jsx 
 * 2. 如果您要獨立部署，請在 Firebase Console 取得 config 並替換下方變數
 */

// 自定義 SVG 圖示組件
const Icon = ({ name, size = 20, className = "" }) => {
  const icons = {
    user: <path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2M12 3a4 4 0 1 0 0 8 4 4 0 0 0 0-8z" />,
    lock: (
      <React.Fragment>
        <rect x="3" y="11" width="18" height="11" rx="2" ry="2" />
        <path d="M7 11V7a5 5 0 0 1 10 0v4" />
      </React.Fragment>
    ),
    arrowRight: (
      <React.Fragment>
        <path d="M5 12h14" />
        <path d="M12 5l7 7-7 7" />
      </React.Fragment>
    ),
    chart: (
      <React.Fragment>
        <path d="M18 20V10" />
        <path d="M12 20V4" />
        <path d="M6 20v-6" />
      </React.Fragment>
    ),
    rotate: (
      <React.Fragment>
        <path d="M21 12a9 9 0 1 1-9-9c2.52 0 4.93 1 6.74 2.74L21 8" />
        <path d="M21 3v5h-5" />
      </React.Fragment>
    ),
    check: (
      <React.Fragment>
        <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14" />
        <polyline points="22 4 12 14.01 9 11.01" />
      </React.Fragment>
    ),
    alert: (
      <React.Fragment>
        <circle cx="12" cy="12" r="10" />
        <line x1="12" y1="8" x2="12" y2="12" />
        <line x1="12" y1="16" x2="12.01" y2="16" />
      </React.Fragment>
    ),
    timer: (
      <React.Fragment>
        <circle cx="12" cy="12" r="10" />
        <polyline points="12 6 12 12 16 14" />
      </React.Fragment>
    ),
    trophy: (
      <React.Fragment>
        <path d="M6 9H4.5a2.5 2.5 0 0 1 0-5H6" />
        <path d="M18 9h1.5a2.5 2.5 0 0 0 0-5H18" />
        <path d="M4 22h16" />
        <path d="M10 14.66V17c0 .55.47.98.97 1.21C11.47 18.44 12 19 12 19s.53-.56 1.03-.79c.5-.23.97-.66.97-1.21v-2.34" />
        <path d="M12 14.66c-2.34-1.31-4-3.85-4-6.66V3h8v5c0 2.81-1.66 5.35-4 6.66z" />
      </React.Fragment>
    ),
    history: (
      <React.Fragment>
        <path d="M3 12a9 9 0 1 0 9-9 9.75 9.75 0 0 0-6.74 2.74L3 8" />
        <path d="M3 3v5h5" />
        <path d="M12 7v5l4 2" />
      </React.Fragment>
    ),
    cap: (
      <React.Fragment>
        <path d="M22 10v6" />
        <path d="M2 10l10-5 10 5-10 5z" />
        <path d="M6 12v5c3 3 9 3 12 0v-5" />
      </React.Fragment>
    ),
    shield: <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z" />,
    globe: (
      <React.Fragment>
        <circle cx="12" cy="12" r="10" />
        <line x1="2" y1="12" x2="22" y2="12" />
        <path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z" />
      </React.Fragment>
    ),
    school: (
      <React.Fragment>
        <path d="m12 3 10 4.5V19a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V7.5L12 3Z" />
        <path d="M12 7v14" />
        <path d="M8 12h8" />
      </React.Fragment>
    ),
    download: (
      <React.Fragment>
        <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4" />
        <path d="M7 10l5 5 5-5" />
        <path d="M12 15V3" />
      </React.Fragment>
    ),
    settings: (
      <React.Fragment>
        <circle cx="12" cy="12" r="3" />
        <path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1 0 2.83 2 2 0 0 1-2.83 0l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-2 2 2 2 0 0 1-2-2v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83 0 2 2 0 0 1 0-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1-2-2 2 2 0 0 1 2-2h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 0-2.83 2 2 0 0 1 2.83 0l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 2-2 2 2 0 0 1 2 2v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 0 2 2 0 0 1 0 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V15z" />
      </React.Fragment>
    )
  };

  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}>
      {icons[name] || null}
    </svg>
  );
};

// Firebase 配置 - 這裡在正式環境需要手動填入，或從環境變數讀取
const getFirebaseConfig = () => {
  try {
    // 優先讀取 Preview 環境提供的配置
    if (typeof __firebase_config !== 'undefined') return JSON.parse(__firebase_config);
    
    // 如果是獨立部署，請在此處填入您的 Firebase 配置 (從 Firebase Console 複製)
    return {
      apiKey: "您的API_KEY",
      authDomain: "您的AUTH_DOMAIN",
      projectId: "您的PROJECT_ID",
      storageBucket: "您的STORAGE_BUCKET",
      messagingSenderId: "您的MESSAGING_SENDER_ID",
      appId: "您的APP_ID"
    };
  } catch (e) {
    return {};
  }
};

const firebaseConfig = getFirebaseConfig();
const app = initializeApp(firebaseConfig);
const auth = getAuth(app);
const db = getFirestore(app);
const appId = typeof __app_id !== 'undefined' ? __app_id : 'fucheng-kh-login-v5';

const App = () => {
  const [user, setUser] = useState(null);
  const [view, setView] = useState('landing'); 
  const [practiceMode, setPracticeMode] = useState('google'); 
  const [grade, setGrade] = useState('');
  const [className, setClassName] = useState('');
  const [seatNumber, setSeatNumber] = useState('');
  const [emailInput, setEmailInput] = useState('');
  const [passwordInput, setPasswordInput] = useState('');
  const [startTime, setStartTime] = useState(null);
  const [endTime, setEndTime] = useState(null);
  const [historyData, setHistoryData] = useState([]);
  const [allLogs, setAllLogs] = useState([]); 
  const [errorMsg, setErrorMsg] = useState('');
  const [teacherPass, setTeacherPass] = useState('');

  const GRADES = ['3', '4', '5', '6'];
  const CLASSES = ['忠', '孝', '仁', '愛'];
  const SEATS = Array.from({ length: 32 }, (_, i) => (i + 1).toString().padStart(2, '0'));

  // 初始化身份驗證
  useEffect(() => {
    const initAuth = async () => {
      try {
        if (typeof __initial_auth_token !== 'undefined' && __initial_auth_token) {
          await signInWithCustomToken(auth, __initial_auth_token);
        } else {
          await signInAnonymously(auth);
        }
      } catch (error) { console.error(error); }
    };
    initAuth();
    const unsubscribe = onAuthStateChanged(auth, setUser);
    return () => unsubscribe();
  }, []);

  // 監聽資料
  useEffect(() => {
    if (!user) return;
    const q = collection(db, 'artifacts', appId, 'public', 'data', 'practice_logs');
    
    const unsubscribe = onSnapshot(q, (snapshot) => {
      const docs = [];
      snapshot.forEach(doc => docs.push({ id: doc.id, ...doc.data() }));
      setAllLogs(docs);

      if (grade && className && seatNumber) {
        const studentDocs = docs.filter(d => d.grade === grade && d.className === className && d.seatNumber === seatNumber);
        studentDocs.sort((a, b) => b.timestamp - a.timestamp);
        setHistoryData(studentDocs);
      }
    }, (error) => {
      console.error("Firestore Listen Error:", error);
    });
    return () => unsubscribe();
  }, [user, grade, className, seatNumber]);

  const startPractice = (mode) => {
    if (!grade || !className || !seatNumber) {
      setErrorMsg('請選好你的年級、班級和座號喔！');
      return;
    }
    setErrorMsg('');
    setPracticeMode(mode);
    setEmailInput('');
    setPasswordInput('');
    setStartTime(Date.now());
    setView(mode === 'google' ? 'step-email' : 'step-openid');
  };

  const finishPractice = async () => {
    if (passwordInput.length < 4 || (practiceMode === 'kh_openid' && emailInput.length < 3)) {
      setErrorMsg('輸入內容太短或格式不對，請再檢查一下！');
      return;
    }
    const finishT = Date.now();
    setEndTime(finishT);
    const duration = (finishT - startTime) / 1000;

    if (user) {
      await addDoc(collection(db, 'artifacts', appId, 'public', 'data', 'practice_logs'), {
        grade, className, seatNumber, duration, mode: practiceMode, timestamp: Date.now(), uid: user.uid
      });
    }
    setView('result');
  };

  const handleTeacherAccess = () => {
    if (teacherPass === 'fcps66') {
      setView('teacher');
      setErrorMsg('');
    } else {
      setErrorMsg('管理員密碼錯誤喔！');
    }
  };

  const exportToCSV = (targetGrade, targetClass) => {
    const filtered = allLogs.filter(log => log.grade === targetGrade && log.className === targetClass);
    if (filtered.length === 0) return;

    const headers = ['年級', '班級', '座號', '模式', '花費秒數', '時間'];
    const rows = filtered.map(log => [
      log.grade, log.className, log.seatNumber, log.mode, log.duration, new Date(log.timestamp).toLocaleString()
    ]);

    const csvContent = "\uFEFF" + [headers, ...rows].map(e => e.join(",")).join("\n");
    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement("a");
    link.setAttribute("href", url);
    link.setAttribute("download", `福誠國小_${targetGrade}年${targetClass}班_練習紀錄.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  };

  const TeacherDashboard = () => {
    const [selGrade, setSelGrade] = useState(GRADES[0]);
    const [selClass, setSelClass] = useState(CLASSES[0]);

    const summaryData = useMemo(() => {
      const result = {};
      SEATS.forEach(s => { result[s] = { google: null, openid: null }; });
      
      allLogs.filter(log => log.grade === selGrade && log.className === selClass).forEach(log => {
        const current = result[log.seatNumber][log.mode];
        if (!current || log.duration < current) {
          result[log.seatNumber][log.mode] = log.duration;
        }
      });
      return result;
    }, [allLogs, selGrade, selClass]);

    return (
      <div className="space-y-4 animate-in fade-in duration-300">
        <div className="flex items-center justify-between mb-4">
          <button onClick={() => setView('landing')} className="p-2 bg-gray-100 rounded-full hover:bg-gray-200 transition-colors">
            <Icon name="arrowRight" className="rotate-180" size={20}/>
          </button>
          <h2 className="text-xl font-black text-blue-800">班級成績試算表</h2>
          <button onClick={() => exportToCSV(selGrade, selClass)} className="p-2 bg-green-100 text-green-700 rounded-lg flex items-center gap-1 text-xs font-bold hover:bg-green-200">
            <Icon name="download" size={14}/> 匯出 CSV
          </button>
        </div>

        <div className="flex gap-2">
          <select className="flex-1 p-2 bg-blue-50 border border-blue-100 rounded-lg text-sm font-bold text-blue-800" value={selGrade} onChange={e=>setSelGrade(e.target.value)}>
            {GRADES.map(g => <option key={g} value={g}>{g} 年級</option>)}
          </select>
          <select className="flex-1 p-2 bg-blue-50 border border-blue-100 rounded-lg text-sm font-bold text-blue-800" value={selClass} onChange={e=>setSelClass(e.target.value)}>
            {CLASSES.map(c => <option key={c} value={c}>{c} 班級</option>)}
          </select>
        </div>

        <div className="border rounded-xl overflow-hidden bg-white shadow-sm overflow-x-auto">
          <table className="w-full text-left text-sm min-w-[350px]">
            <thead className="bg-gray-100 text-gray-500 font-black">
              <tr>
                <th className="p-3 border-b">座號</th>
                <th className="p-3 border-b">Google 最佳 (秒)</th>
                <th className="p-3 border-b">OpenID 最佳 (秒)</th>
              </tr>
            </thead>
            <tbody className="divide-y">
              {SEATS.map(seat => (
                <tr key={seat} className="hover:bg-blue-50 transition-colors">
                  <td className="p-3 font-black text-gray-700 bg-gray-50/50">{seat} 號</td>
                  <td className={`p-3 font-mono ${summaryData[seat].google ? 'text-blue-600 font-bold' : 'text-gray-200'}`}>
                    {summaryData[seat].google?.toFixed(1) || '--'}
                  </td>
                  <td className={`p-3 font-mono ${summaryData[seat].openid ? 'text-emerald-600 font-bold' : 'text-gray-200'}`}>
                    {summaryData[seat].openid?.toFixed(1) || '--'}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    );
  };

  return (
    <div className="min-h-screen bg-slate-100 flex flex-col items-center justify-center p-4 font-sans">
      <div className="max-w-2xl w-full bg-white rounded-2xl shadow-2xl border border-gray-200 overflow-hidden transition-all duration-500" style={{ maxWidth: (view === 'teacher' || view === 'teacher-auth') ? '600px' : '448px' }}>
        
        {/* Header */}
        <div className="p-5 bg-white border-b border-gray-100 flex justify-between items-center">
          <div className="flex flex-col items-center flex-1 text-center">
            <div className="flex items-center gap-2 mb-1 text-blue-800">
               <Icon name="school" size={22} />
               <span className="font-black text-lg tracking-tight">鳳山區福誠國小</span>
            </div>
            <div className="text-sm font-bold text-gray-500 flex items-center gap-1">
              <Icon name="cap" size={16} /> 資訊科技練習平台
            </div>
          </div>
          {view === 'landing' && (
            <button onClick={() => setView('teacher-auth')} className="p-2 text-gray-200 hover:text-blue-500 transition-colors" title="管理後台">
              <Icon name="settings" size={20} />
            </button>
          )}
        </div>

        <div className="p-6">
          {view === 'landing' && (
            <div className="space-y-6 animate-in fade-in duration-300">
              <div className="grid grid-cols-3 gap-3">
                <select className="p-3 bg-gray-50 rounded-xl border font-bold text-sm" value={grade} onChange={e=>setGrade(e.target.value)}>
                  <option value="">年級</option>{GRADES.map(g => <option key={g} value={g}>{g}年</option>)}
                </select>
                <select className="p-3 bg-gray-50 rounded-xl border font-bold text-sm" value={className} onChange={e=>setClassName(e.target.value)}>
                  <option value="">班級</option>{CLASSES.map(c => <option key={c} value={c}>{c}班</option>)}
                </select>
                <select className="p-3 bg-gray-50 rounded-xl border font-bold text-sm" value={seatNumber} onChange={e=>setSeatNumber(e.target.value)}>
                  <option value="">座號</option>{SEATS.map(s => <option key={s} value={s}>{s}號</option>)}
                </select>
              </div>

              {errorMsg && <div className="text-red-500 text-xs bg-red-50 p-3 rounded-lg flex items-center gap-2 border border-red-100 animate-pulse"><Icon name="alert" size={14}/> {errorMsg}</div>}

              <div className="space-y-4 pt-2">
                <button onClick={() => startPractice('google')} className="w-full bg-white border-2 border-gray-200 text-gray-700 hover:border-blue-500 hover:text-blue-600 font-black py-4 rounded-2xl flex items-center justify-center gap-3 transition-all active:scale-95 shadow-sm">
                  <div className="flex text-xl"><span className="text-blue-500">G</span><span className="text-red-500">o</span><span className="text-yellow-500">o</span><span className="text-blue-500">g</span><span className="text-green-500">l</span><span className="text-red-500">e</span></div> 帳號練習
                </button>
                <button onClick={() => startPractice('kh_openid')} className="w-full bg-emerald-600 hover:bg-emerald-700 text-white font-black py-4 rounded-2xl flex items-center justify-center gap-3 shadow-lg shadow-emerald-100 transition-all active:scale-95">
                  <Icon name="shield" size={22} /> 高雄 OpenID 練習
                </button>
              </div>

              {(grade && className && seatNumber) && (
                <button onClick={() => setView('history')} className="w-full text-gray-400 text-xs font-bold hover:text-blue-600 flex items-center justify-center gap-1 pt-2 transition-colors">
                  <Icon name="history" size={14}/> 看看我以前練習的成績
                </button>
              )}
            </div>
          )}

          {view === 'teacher-auth' && (
            <div className="space-y-6 text-center animate-in zoom-in-95 duration-300">
               <h3 className="text-lg font-black text-gray-700">教師後台登入</h3>
               <div className="space-y-4">
                 <input 
                  type="password" 
                  placeholder="請輸入教師管理密碼 (fcps66)" 
                  className="w-full p-4 border rounded-xl text-center outline-none focus:ring-2 focus:ring-blue-500"
                  value={teacherPass}
                  onChange={e => setTeacherPass(e.target.value)}
                  onKeyDown={e => e.key === 'Enter' && handleTeacherAccess()}
                 />
                 {errorMsg && <p className="text-red-500 text-sm font-bold">{errorMsg}</p>}
                 <div className="flex gap-2">
                   <button onClick={() => setView('landing')} className="flex-1 bg-gray-100 font-bold py-3 rounded-xl">返回</button>
                   <button onClick={handleTeacherAccess} className="flex-1 bg-blue-600 text-white font-bold py-3 rounded-xl shadow-lg">進入</button>
                 </div>
               </div>
            </div>
          )}

          {view === 'teacher' && <TeacherDashboard />}

          {/* 學生練習視圖邏輯 */}
          {(view === 'step-email' || view === 'step-openid' || view === 'step-password' || view === 'result' || view === 'history') && (
            <div className="animate-in fade-in duration-300">
               {view === 'step-email' && (
                 <div className="space-y-6">
                    <div className="text-center font-bold text-xl mb-4 text-gray-600">Google 登入</div>
                    <input type="text" autoFocus placeholder="電子郵件" className="w-full p-4 border rounded-lg text-lg outline-none focus:ring-2 focus:ring-blue-500" value={emailInput} onChange={e=>setEmailInput(e.target.value)} onKeyDown={e=>e.key==='Enter' && setView('step-password')} />
                    <button onClick={()=>setView('step-password')} className="w-full bg-blue-600 text-white font-bold py-3 rounded-lg hover:bg-blue-700 transition-colors">下一步</button>
                 </div>
               )}
               {view === 'step-openid' && (
                 <div className="space-y-4">
                    <div className="bg-[#005bab] p-4 text-white rounded-t-lg font-bold -mx-6 -mt-6 mb-4 flex items-center gap-2">
                       <div className="bg-white p-1 rounded text-[#005bab]"><Icon name="globe" size={16}/></div>
                       高雄市單一簽入入口網
                    </div>
                    <div className="space-y-2">
                      <input type="text" placeholder="OpenID 帳號 (例如: st12345)" className="w-full p-4 border rounded-lg outline-none focus:ring-2 focus:ring-blue-500" value={emailInput} onChange={e=>setEmailInput(e.target.value)} />
                      <input type="password" placeholder="密碼" className="w-full p-4 border rounded-lg outline-none focus:ring-2 focus:ring-blue-500" value={passwordInput} onChange={e=>setPasswordInput(e.target.value)} onKeyDown={e=>e.key==='Enter' && finishPractice()} />
                    </div>
                    <button onClick={finishPractice} className="w-full bg-[#f60] text-white font-bold py-4 rounded-xl hover:bg-orange-600 transition-colors shadow-md">登入 (Login)</button>
                 </div>
               )}
               {view === 'step-password' && practiceMode === 'google' && (
                 <div className="space-y-6 text-center">
                    <div className="font-bold text-gray-500 flex items-center justify-center gap-2 p-2 bg-gray-50 rounded-full w-fit mx-auto px-4">
                       <Icon name="user" size={14}/> {emailInput}
                    </div>
                    <input type="password" autoFocus placeholder="輸入密碼" className="w-full p-4 border rounded-lg text-lg outline-none focus:ring-2 focus:ring-blue-500" value={passwordInput} onChange={e=>setPasswordInput(e.target.value)} onKeyDown={e=>e.key==='Enter' && finishPractice()} />
                    <button onClick={finishPractice} className="w-full bg-blue-600 text-white font-bold py-3 rounded-lg hover:bg-blue-700 transition-colors">登入</button>
                 </div>
               )}
               {view === 'result' && (
                 <div className="text-center space-y-6">
                    <div className="text-green-500 flex justify-center py-4"><Icon name="check" size={80}/></div>
                    <div>
                       <h2 className="text-3xl font-black text-gray-800 tracking-tight">登入完成！</h2>
                       <p className="text-gray-500 mt-2 font-bold uppercase tracking-widest text-xs">成功記錄於福誠國小資料庫</p>
                    </div>
                    <div className="bg-blue-50 p-6 rounded-2xl flex justify-between items-center border border-blue-100">
                       <div className="text-left">
                          <p className="text-xs text-blue-400 font-bold uppercase">本次成績</p>
                          <p className="text-4xl font-black text-blue-700">{((endTime - startTime)/1000).toFixed(1)}<span className="text-sm font-normal">s</span></p>
                       </div>
                       <Icon name="trophy" size={48} className="text-yellow-500 opacity-50" />
                    </div>
                    <div className="flex flex-col gap-2">
                       <button onClick={()=>startPractice(practiceMode)} className="w-full bg-blue-600 text-white font-bold py-4 rounded-xl shadow-lg hover:bg-blue-700 transition-all active:scale-95">再練一次</button>
                       <button onClick={()=>setView('landing')} className="w-full text-gray-400 font-bold py-2 hover:underline">回到首頁</button>
                    </div>
                 </div>
               )}
               {view === 'history' && (
                 <div className="space-y-4">
                    <div className="flex items-center justify-between border-b border-gray-100 pb-3">
                       <div className="flex items-center gap-2 font-black text-gray-700">
                          <button onClick={()=>setView('landing')} className="p-1 hover:bg-gray-100 rounded-full"><Icon name="arrowRight" className="rotate-180"/></button> 
                          個人練習紀錄
                       </div>
                       <div className="text-[10px] text-gray-400 font-bold uppercase tracking-wider">{grade}年{className}班 {seatNumber}號</div>
                    </div>
                    <div className="space-y-2 max-h-[350px] overflow-y-auto pr-1">
                      {historyData.length === 0 ? (
                        <div className="text-center py-20 text-gray-300 italic">目前還沒有紀錄喔</div>
                      ) : (
                        historyData.map(log => (
                          <div key={log.id} className="p-4 border border-gray-100 rounded-xl flex justify-between items-center bg-white shadow-sm hover:border-blue-200 transition-colors">
                            <div className="flex flex-col gap-1">
                               <span className={`text-[10px] w-fit px-2 py-0.5 rounded-full font-black uppercase ${log.mode === 'google' ? 'bg-blue-100 text-blue-600' : 'bg-emerald-100 text-emerald-600'}`}>
                                  {log.mode === 'google' ? 'Google' : 'OpenID'}
                               </span>
                               <span className="text-[10px] text-gray-400 font-medium">{new Date(log.timestamp).toLocaleDateString()}</span>
                            </div>
                            <span className="font-black text-blue-600 text-xl tracking-tighter">{log.duration.toFixed(1)}<span className="text-xs ml-0.5">s</span></span>
                          </div>
                        ))
                      )}
                    </div>
                 </div>
               )}
            </div>
          )}
        </div>

        {/* Footer */}
        <div className="p-4 bg-gray-50 border-t flex flex-col items-center gap-1">
           <span className="text-[10px] text-gray-400 font-black tracking-widest uppercase">福誠國小資訊教學管理平台</span>
           <span className="text-[9px] text-gray-300 font-medium italic">管理員密碼：fcps66</span>
        </div>
      </div>
    </div>
  );
};

export default App;
