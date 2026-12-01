import React, { useRef, useState } from 'react';
import {
  AlarmClock,
  Cake,
  Camera,
  ChevronRight,
  FileText,
  History,
  Home,
  Pencil,
  Plus,
  QrCode,
  Upload,
  User,
  X,
} from 'lucide-react';

interface TriggerChip {
  id: string;
  label: string;
  tone: 'coolSlate' | 'warmPeach';
}

interface ScanItem {
  id: string;
  foodName: string;
  category: string;
  status: 'safe' | 'caution' | 'avoid';
  matchedTriggers: string[];
  calories: number;
}

interface MealSlot {
  id: string;
  periodLabel: string;
  timeText: string;
  isEnabled: boolean;
}

const INITIAL_TRIGGERS: TriggerChip[] = [
  { id: 'kopi_susu', label: 'Kopi Susu', tone: 'coolSlate' },
  { id: 'gorengan', label: 'Gorengan', tone: 'warmPeach' },
  { id: 'pedas', label: 'Pedas', tone: 'warmPeach' },
];

const INITIAL_SCANS: ScanItem[] = [
  {
    id: 'scan_01',
    foodName: 'Biskuit Gandum Oat',
    category: 'Camilan Ramah Lambung',
    status: 'safe',
    matchedTriggers: [],
    calories: 130,
  },
  {
    id: 'scan_02',
    foodName: 'Es Kopi Susu Gula Aren',
    category: 'Minuman Kafein',
    status: 'caution',
    matchedTriggers: ['Kopi Susu'],
    calories: 180,
  },
  {
    id: 'scan_03',
    foodName: 'Bubur Ayam Polos (Tanpa Sambal)',
    category: 'Sarapan Lembut',
    status: 'safe',
    matchedTriggers: [],
    calories: 260,
  },
  {
    id: 'scan_04',
    foodName: 'Ayam Geprek Sambal Korek',
    category: 'Makanan Pedas & Goreng',
    status: 'caution',
    matchedTriggers: ['Pedas', 'Gorengan'],
    calories: 450,
  },
  {
    id: 'scan_05',
    foodName: 'Keripik Singkong Kemasan',
    category: 'Camilan Tanpa Label Lengkap',
    status: 'avoid',
    matchedTriggers: [],
    calories: 190,
  },
  {
    id: 'scan_06',
    foodName: 'Air Mineral pH Tinggi',
    category: 'Minuman Kemasan',
    status: 'safe',
    matchedTriggers: [],
    calories: 0,
  },
  {
    id: 'scan_07',
    foodName: 'Roti Tawar Gandum Utuh',
    category: 'Sarapan',
    status: 'safe',
    matchedTriggers: [],
    calories: 160,
  },
  {
    id: 'scan_08',
    foodName: 'Bakwan Jagung Goreng',
    category: 'Gorengan',
    status: 'caution',
    matchedTriggers: ['Gorengan'],
    calories: 210,
  },
  {
    id: 'scan_09',
    foodName: 'Pisang Cavendish Matang',
    category: 'Buah Segar',
    status: 'safe',
    matchedTriggers: [],
    calories: 105,
  },
  {
    id: 'scan_10',
    foodName: 'Kue Basah Tradisional',
    category: 'Jajanan Pasar',
    status: 'avoid',
    matchedTriggers: [],
    calories: 175,
  },
  {
    id: 'scan_11',
    foodName: 'Oatmeal Pisang Madu',
    category: 'Sarapan Lembut',
    status: 'safe',
    matchedTriggers: [],
    calories: 240,
  },
  {
    id: 'scan_12',
    foodName: 'Susu Kedelai Rendah Gula',
    category: 'Minuman Nabati',
    status: 'safe',
    matchedTriggers: [],
    calories: 110,
  },
];

const INITIAL_SLOTS: MealSlot[] = [
  { id: 'pagi', periodLabel: 'Pagi', timeText: '07:00', isEnabled: true },
  { id: 'siang', periodLabel: 'Siang', timeText: '12:30', isEnabled: true },
  { id: 'malam', periodLabel: 'Malam', timeText: '18:30', isEnabled: true },
];

const CONDITION_OPTIONS = [
  'Maag / Gastritis',
  'GERD',
  'Dispepsia',
  'Sensitif Pedas & Kafein',
];

const QUICK_TRIGGER_SUGGESTIONS = [
  'Santan',
  'Asam',
  'Minuman Soda',
  'Mie Instan',
  'Cokelat',
];

const DEFAULT_AVATAR = '/src/assets/images/anika_profile_avatar_1796021128031.jpg';

const AVATAR_PRESETS = [
  { id: 'default', type: 'image' as const, src: DEFAULT_AVATAR, label: 'Anika' },
  { id: 'blue', type: 'color' as const, bg: '#DBEAFE', fg: '#1D4ED8', label: 'Biru' },
  { id: 'peach', type: 'color' as const, bg: '#FFEDD5', fg: '#C2410C', label: 'Peach' },
  { id: 'mint', type: 'color' as const, bg: '#DCFCE7', fg: '#15803D', label: 'Mint' },
];

function calculateAge(birthDateStr: string): number {
  const birth = new Date(birthDateStr + 'T00:00:00');
  if (Number.isNaN(birth.getTime())) return 19;
  const today = new Date();
  let age = today.getFullYear() - birth.getFullYear();
  const mDiff = today.getMonth() - birth.getMonth();
  if (mDiff < 0 || (mDiff === 0 && today.getDate() < birth.getDate())) {
    age--;
  }
  return Math.max(0, age);
}

function getInitials(name: string): string {
  const parts = name.trim().split(/\s+/).filter(Boolean).slice(0, 2);
  return parts.map((p) => p[0]?.toUpperCase() ?? '').join('') || 'HB';
}

export const MobilePreview: React.FC = () => {
  const [activeTab, setActiveTab] = useState<'beranda' | 'scan' | 'profil'>('profil');

  // Editable Profile State
  const [fullName, setFullName] = useState('Anika Putri');
  const [occupation, setOccupation] = useState('Pelajar');
  const [birthDate, setBirthDate] = useState('2007-05-14');
  const [avatarChoice, setAvatarChoice] = useState<string>(DEFAULT_AVATAR);

  // Stomach Profile & Extra Popups
  const [activeCondition, setActiveCondition] = useState('Maag / Gastritis');
  const [triggers, setTriggers] = useState<TriggerChip[]>(INITIAL_TRIGGERS);
  const [reminderEnabled, setReminderEnabled] = useState(true);
  const [mealSlots, setMealSlots] = useState<MealSlot[]>(INITIAL_SLOTS);

  // Modal / Popup states
  const [showEditProfile, setShowEditProfile] = useState(false);
  const [draftName, setDraftName] = useState(fullName);
  const [draftOccupation, setDraftOccupation] = useState(occupation);
  const [draftBirthDate, setDraftBirthDate] = useState(birthDate);
  const [draftAvatar, setDraftAvatar] = useState(avatarChoice);

  const [showEditCondition, setShowEditCondition] = useState(false);
  const [pendingCondition, setPendingCondition] = useState(activeCondition);
  const [showAddTrigger, setShowAddTrigger] = useState(false);
  const [newTriggerInput, setNewTriggerInput] = useState('');
  const [showHistorySheet, setShowHistorySheet] = useState(false);
  const [historyFilter, setHistoryFilter] = useState<'all' | 'safe' | 'caution' | 'avoid'>('all');
  const [showReminderSheet, setShowReminderSheet] = useState(false);
  const [showMedicalSheet, setShowMedicalSheet] = useState(false);
  const [showLogoutConfirm, setShowLogoutConfirm] = useState(false);
  const [toastMessage, setToastMessage] = useState<string | null>(null);
  const [avatarFailed, setAvatarFailed] = useState(false);

  const fileInputRef = useRef<HTMLInputElement | null>(null);

  const computedAge = calculateAge(birthDate);
  const draftComputedAge = calculateAge(draftBirthDate);

  const showToast = (msg: string) => {
    setToastMessage(msg);
    window.setTimeout(() => {
      setToastMessage((prev) => (prev === msg ? null : prev));
    }, 2400);
  };

  const openEditProfile = () => {
    setDraftName(fullName);
    setDraftOccupation(occupation);
    setDraftBirthDate(birthDate);
    setDraftAvatar(avatarChoice);
    setShowEditProfile(true);
  };

  const handleUploadPfp = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    const reader = new FileReader();
    reader.onload = () => {
      if (typeof reader.result === 'string') {
        setDraftAvatar(reader.result);
        setAvatarFailed(false);
      }
    };
    reader.readAsDataURL(file);
  };

  const handleSaveProfile = () => {
    const cleanName = draftName.trim();
    if (!cleanName) return;
    setFullName(cleanName);
    setOccupation(draftOccupation.trim() || 'Pelajar');
    setBirthDate(draftBirthDate);
    setAvatarChoice(draftAvatar);
    setAvatarFailed(false);
    setShowEditProfile(false);
    showToast(`Profil diperbarui (${cleanName}, ${draftComputedAge} tahun)`);
  };

  const handleRemoveTrigger = (id: string) => {
    setTriggers((prev) => prev.filter((item) => item.id !== id));
  };

  const handleAddTrigger = (label: string) => {
    const clean = label.trim();
    if (!clean) return;
    if (triggers.some((t) => t.label.toLowerCase() === clean.toLowerCase())) {
      showToast(`"${clean}" sudah ada di daftar pemicu`);
      return;
    }
    const isCool =
      clean.toLowerCase().includes('kopi') ||
      clean.toLowerCase().includes('teh') ||
      clean.toLowerCase().includes('soda');
    setTriggers((prev) => [
      ...prev,
      {
        id: clean.toLowerCase().replace(/\s+/g, '_') + '_' + Date.now(),
        label: clean,
        tone: isCool ? 'coolSlate' : 'warmPeach',
      },
    ]);
    setNewTriggerInput('');
    setShowAddTrigger(false);
  };

  const toggleSlot = (id: string) => {
    if (!reminderEnabled) return;
    setMealSlots((prev) =>
      prev.map((slot) =>
        slot.id === id ? { ...slot, isEnabled: !slot.isEnabled } : slot
      )
    );
  };

  const activeSlotsCount = mealSlots.filter((s) => s.isEnabled).length;

  const suitableCount = INITIAL_SCANS.filter((item) => item.status === 'safe').length;
  const attentionCount = INITIAL_SCANS.filter((item) => item.status === 'caution').length;
  const unevaluatedCount = INITIAL_SCANS.filter((item) => item.status === 'avoid').length;

  const maxBarValue = Math.max(suitableCount, attentionCount, unevaluatedCount);
  const chartStep =
    maxBarValue <= 5
      ? 1
      : maxBarValue <= 10
        ? 2
        : maxBarValue <= 25
          ? 5
          : maxBarValue <= 50
            ? 10
            : Math.ceil(maxBarValue / 5);
  const chartYMax = chartStep * 5;
  const chartYTicks = Array.from({ length: 6 }, (_, i) => chartYMax - i * chartStep);

  const displayedHistory =
    historyFilter === 'all'
      ? INITIAL_SCANS
      : INITIAL_SCANS.filter((item) => item.status === historyFilter);

  const renderAvatarContent = (choice: string, nameForInitials: string) => {
    const presetColor = AVATAR_PRESETS.find(
      (p) => p.type === 'color' && p.id === choice
    );
    if (presetColor && presetColor.type === 'color') {
      return (
        <div
          className="w-full h-full flex items-center justify-center font-bold text-xl"
          style={{ backgroundColor: presetColor.bg, color: presetColor.fg }}
        >
          {getInitials(nameForInitials)}
        </div>
      );
    }
    if (!avatarFailed && choice) {
      return (
        <img
          src={choice}
          alt={nameForInitials}
          referrerPolicy="no-referrer"
          onError={() => setAvatarFailed(true)}
          className="w-full h-full object-cover"
        />
      );
    }
    return (
      <div className="w-full h-full bg-[#DBEAFE] text-[#1D4ED8] flex items-center justify-center text-xl font-bold">
        {getInitials(nameForInitials)}
      </div>
    );
  };

  return (
    <div className="flex flex-col items-center">
      {/* Phone Frame */}
      <div className="relative w-full max-w-[388px] h-[790px] rounded-[44px] bg-slate-900 p-[10px] shadow-[0_24px_60px_rgba(15,23,42,0.18)] ring-1 ring-slate-800/80">
        {/* Inner Screen */}
        <div
          className="relative w-full h-full rounded-[35px] overflow-hidden flex flex-col bg-white select-none"
          style={{
            background:
              'linear-gradient(180deg, #D5E7FF 0%, #F3F8FF 26%, #FFFFFF 52%, #FFFFFF 100%)',
          }}
        >
          {/* Simulated Status Bar */}
          <div className="flex items-center justify-between px-6 pt-3 pb-1 text-[12px] font-semibold text-slate-900 shrink-0">
            <span className="tabular-nums">11:30</span>
            <div className="w-[86px] h-[22px] bg-black rounded-full" aria-hidden="true" />
            <div className="flex items-center gap-1.5" aria-hidden="true">
              <div className="flex items-end gap-[2px] h-2.5">
                <span className="w-[2.5px] h-1 bg-slate-900 rounded-full" />
                <span className="w-[2.5px] h-1.5 bg-slate-900 rounded-full" />
                <span className="w-[2.5px] h-2 bg-slate-900 rounded-full" />
                <span className="w-[2.5px] h-2.5 bg-slate-900 rounded-full" />
              </div>
              <div className="w-4 h-2.5 border border-slate-900 rounded-[3px] p-[1.5px] flex items-center">
                <div className="w-full h-full bg-slate-900 rounded-[1px]" />
              </div>
            </div>
          </div>

          {/* Scrollable Body */}
          {activeTab === 'profil' ? (
            <div className="flex-1 overflow-y-auto px-5 pt-2 pb-28 space-y-4">
              {/* Centered Title */}
              <h2 className="text-center text-[19px] font-semibold text-[#111827] tracking-tight">
                Profil Saya
              </h2>

              {/* User Summary Row (Editable Name, PFP, Age from Birthday) */}
              <div className="flex items-center gap-4 pt-1">
                <button
                  type="button"
                  onClick={openEditProfile}
                  aria-label="Ubah foto profil"
                  className="relative w-[78px] h-[78px] shrink-0 cursor-pointer group"
                >
                  <div className="w-full h-full rounded-full border-[2.5px] border-white shadow-[0_6px_14px_rgba(30,58,138,0.12)] overflow-hidden">
                    {renderAvatarContent(avatarChoice, fullName)}
                  </div>
                  <span className="absolute -right-0.5 -bottom-0.5 w-6 h-6 rounded-full bg-[#0066FF] border-2 border-white text-white flex items-center justify-center shadow-sm group-hover:scale-105 transition-transform">
                    <Camera className="w-3 h-3" />
                  </span>
                </button>

                <div className="min-w-0 flex-1">
                  <div className="flex items-center gap-1.5">
                    <div className="text-[21px] font-bold text-[#111827] leading-tight truncate">
                      {fullName}
                    </div>
                    <button
                      type="button"
                      onClick={openEditProfile}
                      aria-label="Edit profil"
                      className="p-1 rounded-full text-[#2563EB] hover:bg-blue-100/80 transition-colors cursor-pointer shrink-0"
                    >
                      <Pencil className="w-3.5 h-3.5" />
                    </button>
                  </div>
                  <div className="text-[13px] font-medium text-[#6B7280] mt-0.5 tabular-nums">
                    {occupation} • {computedAge} tahun
                  </div>
                  <button
                    type="button"
                    onClick={() => {
                      setPendingCondition(activeCondition);
                      setShowEditCondition(true);
                    }}
                    className="mt-2 inline-flex items-center px-3 py-1 rounded-full bg-[#EAF2FF] border border-[#8EC5FF] text-[12px] font-semibold text-[#2563EB] hover:bg-blue-100/80 transition-colors cursor-pointer"
                  >
                    Profil Aktif: {activeCondition}
                  </button>
                </div>
              </div>

              {/* Evaluation Bar Chart Card */}
              <div className="bg-[#EEF3FB] rounded-[20px] px-4 pt-5 pb-4">
                <div className="h-[156px] flex items-stretch gap-2.5">
                  {/* Y-axis ticks */}
                  <div className="w-6 flex flex-col justify-between items-end text-[12px] font-medium text-[#1F2937] tabular-nums leading-none">
                    {chartYTicks.map((tick) => (
                      <span key={tick}>{tick}</span>
                    ))}
                  </div>

                  {/* Plot area */}
                  <div className="relative flex-1 my-[5px]">
                    {/* 6 horizontal grid lines */}
                    <div className="absolute inset-0 flex flex-col justify-between pointer-events-none">
                      {[0, 1, 2, 3, 4, 5].map((idx) => (
                        <div key={idx} className="h-px bg-[#D5DCE8] w-full" />
                      ))}
                    </div>

                    {/* 3 rounded vertical bars */}
                    <div className="relative z-10 h-full grid grid-cols-3 gap-3 items-end">
                      <button
                        type="button"
                        title={`Berpotensi Cocok: ${suitableCount}`}
                        aria-label={`Berpotensi Cocok: ${suitableCount}`}
                        onClick={() => {
                          setHistoryFilter('safe');
                          setShowHistorySheet(true);
                        }}
                        style={{ height: `${(suitableCount / chartYMax) * 100}%` }}
                        className="w-full rounded-[8px] bg-[#A6F000] hover:brightness-95 transition-all cursor-pointer"
                      />
                      <button
                        type="button"
                        title={`Perlu diperhatikan: ${attentionCount}`}
                        aria-label={`Perlu diperhatikan: ${attentionCount}`}
                        onClick={() => {
                          setHistoryFilter('caution');
                          setShowHistorySheet(true);
                        }}
                        style={{ height: `${(attentionCount / chartYMax) * 100}%` }}
                        className="w-full rounded-[8px] bg-[#007BFF] hover:brightness-95 transition-all cursor-pointer"
                      />
                      <button
                        type="button"
                        title={`Belum dievaluasi: ${unevaluatedCount}`}
                        aria-label={`Belum dievaluasi: ${unevaluatedCount}`}
                        onClick={() => {
                          setHistoryFilter('avoid');
                          setShowHistorySheet(true);
                        }}
                        style={{ height: `${(unevaluatedCount / chartYMax) * 100}%` }}
                        className="w-full rounded-[8px] bg-[#083B66] hover:brightness-110 transition-all cursor-pointer"
                      />
                    </div>
                  </div>
                </div>

                {/* X-axis 2-line labels */}
                <div className="flex items-start gap-2.5 mt-2">
                  <div className="w-6 shrink-0" />
                  <div className="flex-1 grid grid-cols-3 gap-3 text-center text-[11.5px] font-medium text-[#111827] leading-tight">
                    <span>
                      Berpotensi
                      <br />
                      Cocok
                    </span>
                    <span>
                      Perlu
                      <br />
                      diperhatikan
                    </span>
                    <span>
                      Belum
                      <br />
                      dievaluasi
                    </span>
                  </div>
                </div>
              </div>

              {/* Stomach Health Profile Card */}
              <div className="bg-white rounded-[18px] border border-[#93C5FD] p-4 shadow-[0_4px_12px_rgba(59,130,246,0.06)]">
                <div className="flex items-center justify-between gap-2">
                  <h3 className="text-[16px] font-bold text-[#111827]">
                    Profil Kesehatan Lambung
                  </h3>
                  <button
                    type="button"
                    onClick={() => {
                      setPendingCondition(activeCondition);
                      setShowEditCondition(true);
                    }}
                    className="text-[14px] font-semibold text-[#0066FF] hover:text-blue-700 px-1.5 py-0.5 rounded cursor-pointer"
                  >
                    Ubah
                  </button>
                </div>

                <div className="text-[13px] font-medium text-[#6B7280] mt-2 mb-3">
                  Pemicu Pribadi
                </div>

                <div className="flex flex-wrap gap-2.5 items-center">
                  {triggers.map((chip) => {
                    const isCool = chip.tone === 'coolSlate';
                    return (
                      <span
                        key={chip.id}
                        className={`inline-flex items-center gap-1.5 pl-3.5 pr-2 py-1.5 rounded-full text-[13.5px] font-medium ${
                          isCool
                            ? 'bg-[#E5EDF8] text-[#334155]'
                            : 'bg-[#FCE8D5] text-[#475569]'
                        }`}
                      >
                        <span>{chip.label}</span>
                        <button
                          type="button"
                          onClick={() => handleRemoveTrigger(chip.id)}
                          aria-label={`Hapus ${chip.label}`}
                          className="p-0.5 rounded-full hover:bg-black/10 transition-colors cursor-pointer"
                        >
                          <X className="w-3.5 h-3.5" />
                        </button>
                      </span>
                    );
                  })}

                  <button
                    type="button"
                    onClick={() => setShowAddTrigger(true)}
                    className="inline-flex items-center gap-1 px-3.5 py-1.5 rounded-full border border-[#3B82F6] bg-white text-[13.5px] font-semibold text-[#0066FF] hover:bg-blue-50 transition-colors cursor-pointer"
                  >
                    <Plus className="w-4 h-4" />
                    <span>Tambah</span>
                  </button>
                </div>
              </div>

              {/* Compact 3-row Menu Card (opens pop-ups) */}
              <div className="bg-white rounded-[18px] border border-[#E5E7EB] shadow-[0_3px_10px_rgba(0,0,0,0.03)] overflow-hidden divide-y divide-slate-100">
                <button
                  type="button"
                  onClick={() => {
                    setHistoryFilter('all');
                    setShowHistorySheet(true);
                  }}
                  className="w-full px-3.5 py-3 flex items-center gap-3 hover:bg-slate-50/70 transition-colors cursor-pointer text-left"
                >
                  <div className="w-8 h-8 rounded-[9px] bg-[#EBF3FF] text-[#0066FF] flex items-center justify-center shrink-0">
                    <History className="w-4 h-4" />
                  </div>
                  <span className="flex-1 text-[13.5px] font-semibold text-[#111827] truncate">
                    Riwayat Scan Lengkap
                  </span>
                  <span className="text-[12px] font-semibold text-[#6B7280] shrink-0">
                    {INITIAL_SCANS.length} item
                  </span>
                  <ChevronRight className="w-4 h-4 text-slate-400 shrink-0" />
                </button>

                <button
                  type="button"
                  onClick={() => setShowReminderSheet(true)}
                  className="w-full px-3.5 py-3 flex items-center gap-3 hover:bg-slate-50/70 transition-colors cursor-pointer text-left"
                >
                  <div className="w-8 h-8 rounded-[9px] bg-[#EBF3FF] text-[#0066FF] flex items-center justify-center shrink-0">
                    <AlarmClock className="w-4 h-4" />
                  </div>
                  <span className="flex-1 text-[13.5px] font-semibold text-[#111827] truncate">
                    Pengingat Jam Makan
                  </span>
                  <span
                    className={`text-[12px] font-semibold shrink-0 ${
                      reminderEnabled ? 'text-[#0066FF]' : 'text-[#6B7280]'
                    }`}
                  >
                    {reminderEnabled
                      ? `Aktif (${activeSlotsCount} jadwal)`
                      : 'Nonaktif'}
                  </span>
                  <ChevronRight className="w-4 h-4 text-slate-400 shrink-0" />
                </button>

                <button
                  type="button"
                  onClick={() => setShowMedicalSheet(true)}
                  className="w-full px-3.5 py-3 flex items-center gap-3 hover:bg-slate-50/70 transition-colors cursor-pointer text-left"
                >
                  <div className="w-8 h-8 rounded-[9px] bg-[#F3F4F6] text-[#374151] flex items-center justify-center shrink-0">
                    <FileText className="w-4 h-4" />
                  </div>
                  <span className="flex-1 text-[13.5px] font-semibold text-[#111827] truncate">
                    Referensi &amp; Disclaimer Medis
                  </span>
                  <ChevronRight className="w-4 h-4 text-slate-400 shrink-0" />
                </button>
              </div>

              {/* Logout Button */}
              <div className="pt-1">
                <button
                  type="button"
                  onClick={() => setShowLogoutConfirm(true)}
                  className="w-full h-[50px] rounded-[14px] bg-[#EF4444] hover:bg-red-600 active:scale-[0.99] text-white text-[15.5px] font-bold transition-all shadow-sm cursor-pointer"
                >
                  Logout
                </button>
              </div>
            </div>
          ) : (
            <div className="flex-1 flex flex-col items-center justify-center px-6 text-center pb-24">
              <div className="w-14 h-14 rounded-2xl bg-blue-50 text-[#0066FF] flex items-center justify-center mb-3">
                {activeTab === 'beranda' ? (
                  <Home className="w-7 h-7" />
                ) : (
                  <QrCode className="w-7 h-7" />
                )}
              </div>
              <div className="text-[17px] font-bold text-slate-900">
                {activeTab === 'beranda'
                  ? 'Tab Beranda (HomeScreen)'
                  : 'Tab Scanner Barcode (ScannerScreen)'}
              </div>
              <p className="text-[13px] text-slate-500 mt-1.5 max-w-[260px]">
                Dikelola oleh MainNavShell di repo HealBite. Ketuk tab Profil
                untuk kembali ke layar Profil Saya.
              </p>
              <button
                type="button"
                onClick={() => setActiveTab('profil')}
                className="mt-4 px-4 py-2 rounded-xl bg-[#0066FF] text-white text-[13px] font-semibold cursor-pointer"
              >
                Kembali ke Profil Saya
              </button>
            </div>
          )}

          {/* Floating Bottom Navigation Bar */}
          <div className="absolute bottom-4 left-5 right-5 z-20">
            <div className="h-[72px] rounded-full bg-white px-5 shadow-[0_8px_24px_rgba(15,23,42,0.10)] border border-slate-100 flex items-center justify-between">
              <button
                type="button"
                onClick={() => setActiveTab('beranda')}
                className={`w-[68px] py-1.5 rounded-[18px] flex flex-col items-center justify-center transition-colors cursor-pointer ${
                  activeTab === 'beranda'
                    ? 'bg-[#DBEAFE] text-[#1D4ED8]'
                    : 'text-[#1F2937] hover:bg-slate-100/70'
                }`}
              >
                <Home className="w-5 h-5" />
                <span className="text-[11px] font-medium mt-0.5">Beranda</span>
              </button>

              <button
                type="button"
                onClick={() => setActiveTab('scan')}
                aria-label="Scan Makanan"
                className="w-[50px] h-[50px] rounded-full bg-[#0066FF] hover:bg-blue-700 text-white flex items-center justify-center shadow-[0_6px_16px_rgba(0,102,255,0.35)] transition-transform active:scale-95 cursor-pointer"
              >
                <QrCode className="w-6 h-6" />
              </button>

              <button
                type="button"
                onClick={() => setActiveTab('profil')}
                className={`w-[68px] py-1.5 rounded-[18px] flex flex-col items-center justify-center transition-colors cursor-pointer ${
                  activeTab === 'profil'
                    ? 'bg-[#DBEAFE] text-[#1D4ED8]'
                    : 'text-[#1F2937] hover:bg-slate-100/70'
                }`}
              >
                <User className="w-5 h-5" />
                <span
                  className={`text-[11px] mt-0.5 ${
                    activeTab === 'profil' ? 'font-bold' : 'font-medium'
                  }`}
                >
                  Profil
                </span>
              </button>
            </div>
          </div>

          {/* Home Indicator */}
          <div className="absolute bottom-1.5 left-1/2 -translate-x-1/2 w-28 h-1 rounded-full bg-slate-900/90 pointer-events-none z-30" />

          {/* In-Phone Toast */}
          {toastMessage && (
            <div className="absolute top-12 left-5 right-5 z-50 flex justify-center pointer-events-none">
              <div className="bg-slate-900/90 text-white text-[12px] font-medium px-3.5 py-2 rounded-full shadow-lg">
                {toastMessage}
              </div>
            </div>
          )}

          {/* Bottom Sheet: Edit Profil (Name, PFP, Occupation, Birthday -> Auto Age) */}
          {showEditProfile && (
            <div className="absolute inset-0 z-40 bg-black/40 flex items-end">
              <div className="w-full bg-white rounded-t-[24px] p-5 pb-6 space-y-3.5 shadow-2xl max-h-[86%] overflow-y-auto">
                <div className="w-10 h-1 bg-slate-300 rounded-full mx-auto" />
                <div className="flex items-center justify-between">
                  <h4 className="text-[16.5px] font-bold text-slate-900">
                    Edit Profil Saya
                  </h4>
                  <button
                    type="button"
                    onClick={() => setShowEditProfile(false)}
                    className="p-1 rounded-full hover:bg-slate-100 cursor-pointer"
                  >
                    <X className="w-4 h-4 text-slate-500" />
                  </button>
                </div>

                {/* PFP Selector + Upload */}
                <div>
                  <div className="text-[12px] font-semibold text-slate-600 mb-2">
                    Foto Profil (PFP)
                  </div>
                  <div className="flex items-center gap-2.5 flex-wrap">
                    {AVATAR_PRESETS.map((preset) => {
                      const val =
                        preset.type === 'image' ? preset.src : preset.id;
                      const active = draftAvatar === val;
                      return (
                        <button
                          key={preset.id}
                          type="button"
                          onClick={() => {
                            setDraftAvatar(val);
                            setAvatarFailed(false);
                          }}
                          className={`w-11 h-11 rounded-full overflow-hidden border-2 transition-transform cursor-pointer ${
                            active
                              ? 'border-[#0066FF] scale-105'
                              : 'border-slate-200'
                          }`}
                        >
                          {preset.type === 'image' ? (
                            <img
                              src={preset.src}
                              alt={preset.label}
                              className="w-full h-full object-cover"
                            />
                          ) : (
                            <div
                              className="w-full h-full flex items-center justify-center text-xs font-bold"
                              style={{
                                backgroundColor: preset.bg,
                                color: preset.fg,
                              }}
                            >
                              {getInitials(draftName)}
                            </div>
                          )}
                        </button>
                      );
                    })}

                    <input
                      ref={fileInputRef}
                      type="file"
                      accept="image/*"
                      onChange={handleUploadPfp}
                      className="hidden"
                    />
                    <button
                      type="button"
                      onClick={() => fileInputRef.current?.click()}
                      className="inline-flex items-center gap-1.5 px-3 py-2 rounded-full border border-slate-300 text-[12px] font-semibold text-slate-700 hover:bg-slate-50 cursor-pointer"
                    >
                      <Upload className="w-3.5 h-3.5 text-[#0066FF]" />
                      <span>Upload Foto</span>
                    </button>
                  </div>
                </div>

                {/* Nama */}
                <div>
                  <label className="block text-[12px] font-semibold text-slate-600 mb-1">
                    Nama Lengkap
                  </label>
                  <input
                    type="text"
                    value={draftName}
                    onChange={(e) => setDraftName(e.target.value)}
                    placeholder="Masukkan nama lengkap"
                    className="w-full px-3.5 py-2 rounded-xl border border-slate-300 text-[13.5px] focus:outline-none focus:border-[#0066FF]"
                  />
                </div>

                {/* Status / Pekerjaan */}
                <div>
                  <label className="block text-[12px] font-semibold text-slate-600 mb-1">
                    Status / Pekerjaan
                  </label>
                  <input
                    type="text"
                    value={draftOccupation}
                    onChange={(e) => setDraftOccupation(e.target.value)}
                    placeholder="Contoh: Pelajar, Mahasiswa, Karyawan"
                    className="w-full px-3.5 py-2 rounded-xl border border-slate-300 text-[13.5px] focus:outline-none focus:border-[#0066FF]"
                  />
                </div>

                {/* Tanggal Lahir -> Auto Age */}
                <div>
                  <div className="flex items-center justify-between mb-1">
                    <label className="text-[12px] font-semibold text-slate-600 flex items-center gap-1">
                      <Cake className="w-3.5 h-3.5 text-[#0066FF]" />
                      <span>Tanggal Lahir</span>
                    </label>
                    <span className="px-2.5 py-0.5 rounded-full bg-[#EBF3FF] text-[#0066FF] text-[11.5px] font-bold tabular-nums">
                      Umur: {draftComputedAge} tahun
                    </span>
                  </div>
                  <input
                    type="date"
                    value={draftBirthDate}
                    max={new Date().toISOString().split('T')[0]}
                    onChange={(e) => setDraftBirthDate(e.target.value)}
                    className="w-full px-3.5 py-2 rounded-xl border border-slate-300 text-[13.5px] tabular-nums focus:outline-none focus:border-[#0066FF]"
                  />
                </div>

                <div className="flex gap-2 pt-1">
                  <button
                    type="button"
                    onClick={() => setShowEditProfile(false)}
                    className="flex-1 py-2.5 rounded-xl border border-slate-200 text-[13.5px] font-semibold text-slate-600 cursor-pointer"
                  >
                    Batal
                  </button>
                  <button
                    type="button"
                    onClick={handleSaveProfile}
                    className="flex-1 py-2.5 rounded-xl bg-[#0066FF] text-white text-[13.5px] font-semibold cursor-pointer"
                  >
                    Simpan Profil
                  </button>
                </div>
              </div>
            </div>
          )}

          {/* Bottom Sheet: Ubah Kondisi Lambung */}
          {showEditCondition && (
            <div className="absolute inset-0 z-40 bg-black/40 flex items-end">
              <div className="w-full bg-white rounded-t-[24px] p-5 pb-7 space-y-3 shadow-2xl">
                <div className="w-10 h-1 bg-slate-300 rounded-full mx-auto mb-1" />
                <h4 className="text-[16.5px] font-bold text-slate-900">
                  Ubah Kondisi Lambung Aktif
                </h4>
                <p className="text-[12.5px] text-slate-500">
                  Menyesuaikan peringatan kecocokan makanan saat scan.
                </p>
                <div className="space-y-1.5 pt-1">
                  {CONDITION_OPTIONS.map((opt) => (
                    <label
                      key={opt}
                      className={`flex items-center gap-3 p-2.5 rounded-xl border cursor-pointer ${
                        pendingCondition === opt
                          ? 'border-[#0066FF] bg-blue-50/60'
                          : 'border-slate-200'
                      }`}
                    >
                      <input
                        type="radio"
                        name="condition"
                        checked={pendingCondition === opt}
                        onChange={() => setPendingCondition(opt)}
                        className="accent-[#0066FF]"
                      />
                      <span className="text-[13.5px] font-semibold text-slate-800">
                        {opt}
                      </span>
                    </label>
                  ))}
                </div>
                <div className="flex gap-2 pt-2">
                  <button
                    type="button"
                    onClick={() => setShowEditCondition(false)}
                    className="flex-1 py-2.5 rounded-xl border border-slate-200 text-[13.5px] font-semibold text-slate-600 cursor-pointer"
                  >
                    Batal
                  </button>
                  <button
                    type="button"
                    onClick={() => {
                      setActiveCondition(pendingCondition);
                      setShowEditCondition(false);
                      showToast(`Profil diperbarui: ${pendingCondition}`);
                    }}
                    className="flex-1 py-2.5 rounded-xl bg-[#0066FF] text-white text-[13.5px] font-semibold cursor-pointer"
                  >
                    Simpan
                  </button>
                </div>
              </div>
            </div>
          )}

          {/* Bottom Sheet: Tambah Pemicu Pribadi */}
          {showAddTrigger && (
            <div className="absolute inset-0 z-40 bg-black/40 flex items-end">
              <div className="w-full bg-white rounded-t-[24px] p-5 pb-7 space-y-3 shadow-2xl">
                <div className="w-10 h-1 bg-slate-300 rounded-full mx-auto mb-1" />
                <div className="flex items-center justify-between">
                  <h4 className="text-[16.5px] font-bold text-slate-900">
                    Tambah Pemicu Pribadi
                  </h4>
                  <button
                    type="button"
                    onClick={() => setShowAddTrigger(false)}
                    className="p-1 rounded-full hover:bg-slate-100 cursor-pointer"
                  >
                    <X className="w-4 h-4 text-slate-500" />
                  </button>
                </div>
                <input
                  type="text"
                  value={newTriggerInput}
                  onChange={(e) => setNewTriggerInput(e.target.value)}
                  placeholder="Contoh: Seblak, Teh Manis, Cokelat..."
                  onKeyDown={(e) => {
                    if (e.key === 'Enter') handleAddTrigger(newTriggerInput);
                  }}
                  className="w-full px-3.5 py-2.5 rounded-xl border border-slate-300 text-[13.5px] focus:outline-none focus:border-[#0066FF]"
                />
                <div>
                  <div className="text-[12px] font-semibold text-slate-500 mb-2">
                    Saran cepat:
                  </div>
                  <div className="flex flex-wrap gap-1.5">
                    {QUICK_TRIGGER_SUGGESTIONS.map((item) => (
                      <button
                        key={item}
                        type="button"
                        onClick={() => handleAddTrigger(item)}
                        className="px-3 py-1 rounded-full bg-slate-100 hover:bg-slate-200 text-[12.5px] font-medium text-slate-700 cursor-pointer"
                      >
                        + {item}
                      </button>
                    ))}
                  </div>
                </div>
                <button
                  type="button"
                  onClick={() => handleAddTrigger(newTriggerInput)}
                  className="w-full py-2.5 rounded-xl bg-[#0066FF] text-white text-[13.5px] font-semibold cursor-pointer"
                >
                  Tambahkan
                </button>
              </div>
            </div>
          )}

          {/* Pop-up Sheet: Pengingat Jam Makan */}
          {showReminderSheet && (
            <div className="absolute inset-0 z-40 bg-black/40 flex items-end">
              <div className="w-full bg-white rounded-t-[24px] p-5 pb-7 space-y-4 shadow-2xl">
                <div className="w-10 h-1 bg-slate-300 rounded-full mx-auto" />
                <div className="flex items-center justify-between gap-3">
                  <div>
                    <h4 className="text-[16.5px] font-bold text-slate-900">
                      Pengingat Jam Makan
                    </h4>
                    <p className="text-[12.5px] text-slate-500">
                      Jaga lambung tetap terisi tepat waktu
                    </p>
                  </div>
                  <button
                    type="button"
                    role="switch"
                    aria-checked={reminderEnabled}
                    aria-label="Aktifkan pengingat jam makan"
                    onClick={() => setReminderEnabled((prev) => !prev)}
                    className={`relative w-11 h-6 rounded-full transition-colors cursor-pointer shrink-0 ${
                      reminderEnabled ? 'bg-[#0066FF]' : 'bg-slate-300'
                    }`}
                  >
                    <span
                      className={`absolute top-0.5 left-0.5 w-5 h-5 rounded-full bg-white shadow transition-transform ${
                        reminderEnabled ? 'translate-x-5' : 'translate-x-0'
                      }`}
                    />
                  </button>
                </div>

                <div className="grid grid-cols-3 gap-2">
                  {mealSlots.map((slot) => {
                    const active = reminderEnabled && slot.isEnabled;
                    return (
                      <button
                        key={slot.id}
                        type="button"
                        disabled={!reminderEnabled}
                        onClick={() => toggleSlot(slot.id)}
                        className={`rounded-xl py-2.5 px-2 border text-center transition-colors ${
                          active
                            ? 'bg-[#EFF6FF] border-[#BFDBFE] cursor-pointer'
                            : 'bg-[#F3F4F6] border-[#E5E7EB] opacity-75 cursor-pointer'
                        }`}
                      >
                        <div
                          className={`text-[11.5px] font-semibold ${
                            active ? 'text-[#1D4ED8]' : 'text-[#6B7280]'
                          }`}
                        >
                          {slot.periodLabel}
                        </div>
                        <div
                          className={`text-[14.5px] font-bold tabular-nums mt-0.5 ${
                            active ? 'text-[#111827]' : 'text-[#9CA3AF]'
                          }`}
                        >
                          {slot.timeText}
                        </div>
                      </button>
                    );
                  })}
                </div>

                <button
                  type="button"
                  onClick={() => {
                    setShowReminderSheet(false);
                    showToast('Pengingat jam makan disimpan');
                  }}
                  className="w-full py-2.5 rounded-xl bg-[#0066FF] text-white text-[13.5px] font-semibold cursor-pointer"
                >
                  Selesai
                </button>
              </div>
            </div>
          )}

          {/* Pop-up Sheet: Riwayat Scan Lengkap */}
          {showHistorySheet && (
            <div className="absolute inset-0 z-40 bg-black/40 flex items-end">
              <div className="w-full h-[78%] bg-white rounded-t-[24px] flex flex-col shadow-2xl">
                <div className="pt-3 px-5 pb-3 border-b border-slate-100">
                  <div className="w-10 h-1 bg-slate-300 rounded-full mx-auto mb-3" />
                  <div className="flex items-center justify-between">
                    <h4 className="text-[16.5px] font-bold text-slate-900">
                      Riwayat Scan Lengkap
                    </h4>
                    <button
                      type="button"
                      onClick={() => setShowHistorySheet(false)}
                      className="p-1 rounded-full hover:bg-slate-100 cursor-pointer"
                    >
                      <X className="w-4.5 h-4.5 text-slate-500" />
                    </button>
                  </div>
                  <div className="flex gap-1.5 mt-2.5 overflow-x-auto pb-0.5">
                    <button
                      type="button"
                      onClick={() => setHistoryFilter('all')}
                      className={`px-2.5 py-1 rounded-full text-[11px] font-semibold whitespace-nowrap shrink-0 cursor-pointer ${
                        historyFilter === 'all'
                          ? 'bg-slate-900 text-white'
                          : 'bg-slate-100 text-slate-600'
                      }`}
                    >
                      Semua ({INITIAL_SCANS.length})
                    </button>
                    <button
                      type="button"
                      onClick={() => setHistoryFilter('safe')}
                      className={`px-2.5 py-1 rounded-full text-[11px] font-semibold whitespace-nowrap shrink-0 cursor-pointer ${
                        historyFilter === 'safe'
                          ? 'bg-[#4D7C0F] text-white'
                          : 'bg-slate-100 text-slate-600'
                      }`}
                    >
                      Berpotensi Cocok ({suitableCount})
                    </button>
                    <button
                      type="button"
                      onClick={() => setHistoryFilter('caution')}
                      className={`px-2.5 py-1 rounded-full text-[11px] font-semibold whitespace-nowrap shrink-0 cursor-pointer ${
                        historyFilter === 'caution'
                          ? 'bg-[#007BFF] text-white'
                          : 'bg-slate-100 text-slate-600'
                      }`}
                    >
                      Perlu diperhatikan ({attentionCount})
                    </button>
                    <button
                      type="button"
                      onClick={() => setHistoryFilter('avoid')}
                      className={`px-2.5 py-1 rounded-full text-[11px] font-semibold whitespace-nowrap shrink-0 cursor-pointer ${
                        historyFilter === 'avoid'
                          ? 'bg-[#083B66] text-white'
                          : 'bg-slate-100 text-slate-600'
                      }`}
                    >
                      Belum dievaluasi ({unevaluatedCount})
                    </button>
                  </div>
                </div>
                <div className="flex-1 overflow-y-auto p-4 space-y-2.5">
                  {displayedHistory.map((item) => (
                    <div
                      key={item.id}
                      className="p-3 rounded-xl bg-slate-50 border border-slate-200/80 flex items-center justify-between gap-2"
                    >
                      <div className="min-w-0">
                        <div className="text-[13.5px] font-bold text-slate-900 truncate">
                          {item.foodName}
                        </div>
                        <div className="text-[11.5px] text-slate-500 mt-0.5">
                          {item.matchedTriggers.length > 0
                            ? `Pemicu: ${item.matchedTriggers.join(', ')} • ${item.calories} kkal`
                            : `${item.category} • ${item.calories} kkal`}
                        </div>
                      </div>
                      <StatusPill status={item.status} />
                    </div>
                  ))}
                </div>
              </div>
            </div>
          )}

          {/* Pop-up Sheet: Referensi & Disclaimer Medis */}
          {showMedicalSheet && (
            <div className="absolute inset-0 z-40 bg-black/40 flex items-end">
              <div className="w-full bg-white rounded-t-[24px] p-5 pb-7 space-y-3 shadow-2xl">
                <div className="w-10 h-1 bg-slate-300 rounded-full mx-auto mb-1" />
                <h4 className="text-[16.5px] font-bold text-slate-900">
                  Referensi &amp; Disclaimer Medis
                </h4>
                <p className="text-[12.5px] text-slate-600 leading-relaxed">
                  <strong>1. Referensi Klinis:</strong> Kategori pemicu makanan
                  merujuk pada panduan pola makan gastritis &amp; GERD (Kemenkes RI
                  &amp; ACG) mengenai pembatasan makanan pedas, berlemak tinggi,
                  kafein, dan minuman berkarbonasi.
                </p>
                <p className="text-[12.5px] text-slate-600 leading-relaxed">
                  <strong>2. Disclaimer Medis:</strong> HealBite adalah
                  pendamping informasi nutrisi harian dan bukan pengganti
                  konsultasi atau diagnosis dokter.
                </p>
                <button
                  type="button"
                  onClick={() => setShowMedicalSheet(false)}
                  className="w-full py-2.5 rounded-xl bg-[#0066FF] text-white text-[13.5px] font-semibold cursor-pointer"
                >
                  Saya Mengerti
                </button>
              </div>
            </div>
          )}

          {/* Dialog: Konfirmasi Logout */}
          {showLogoutConfirm && (
            <div className="absolute inset-0 z-40 bg-black/40 flex items-center justify-center p-5">
              <div className="w-full bg-white rounded-2xl p-5 space-y-3 shadow-2xl">
                <h4 className="text-[16px] font-bold text-slate-900">
                  Keluar dari HealBite?
                </h4>
                <p className="text-[13px] text-slate-600">
                  Anda perlu masuk kembali untuk mengakses riwayat scan dan
                  profil lambung Anda.
                </p>
                <div className="flex gap-2 pt-1">
                  <button
                    type="button"
                    onClick={() => setShowLogoutConfirm(false)}
                    className="flex-1 py-2 rounded-xl border border-slate-200 text-[13px] font-semibold text-slate-700 cursor-pointer"
                  >
                    Batal
                  </button>
                  <button
                    type="button"
                    onClick={() => {
                      setShowLogoutConfirm(false);
                      showToast('FirebaseAuth.signOut() dipanggil');
                    }}
                    className="flex-1 py-2 rounded-xl bg-[#EF4444] text-white text-[13px] font-semibold cursor-pointer"
                  >
                    Logout
                  </button>
                </div>
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
};

const StatusPill: React.FC<{ status: ScanItem['status'] }> = ({ status }) => {
  if (status === 'safe') {
    return (
      <span className="shrink-0 px-2.5 py-0.5 rounded-full bg-[#ECFCCB] text-[#3F6212] text-[11px] font-semibold">
        Berpotensi Cocok
      </span>
    );
  }
  if (status === 'caution') {
    return (
      <span className="shrink-0 px-2.5 py-0.5 rounded-full bg-[#DBEAFE] text-[#1D4ED8] text-[11px] font-semibold">
        Perlu Diperhatikan
      </span>
    );
  }
  return (
    <span className="shrink-0 px-2.5 py-0.5 rounded-full bg-[#E2E8F0] text-[#0F172A] text-[11px] font-semibold">
      Belum Dievaluasi
    </span>
  );
};
