"use client";

import Link from "next/link";
import { fsmsModules } from "./product-catalog";

const card = "rounded-2xl border border-gray-200 bg-white shadow-theme-xs dark:border-gray-800 dark:bg-white/[0.03]";

const accentClasses = {
  cyan: "from-cyan-500 to-sky-500 bg-cyan-50 text-cyan-700 dark:bg-cyan-500/10 dark:text-cyan-300",
  blue: "from-blue-500 to-indigo-500 bg-blue-50 text-blue-700 dark:bg-blue-500/10 dark:text-blue-300",
  emerald: "from-emerald-500 to-teal-500 bg-emerald-50 text-emerald-700 dark:bg-emerald-500/10 dark:text-emerald-300",
  amber: "from-amber-500 to-orange-500 bg-amber-50 text-amber-700 dark:bg-amber-500/10 dark:text-amber-300",
  violet: "from-violet-500 to-purple-500 bg-violet-50 text-violet-700 dark:bg-violet-500/10 dark:text-violet-300",
  rose: "from-rose-500 to-pink-500 bg-rose-50 text-rose-700 dark:bg-rose-500/10 dark:text-rose-300",
};

export default function FsmsSuitePage() {
  return (
    <>
      <section className="relative overflow-hidden rounded-3xl bg-gray-950 px-6 py-8 text-white shadow-xl md:px-9 md:py-10">
        <div className="absolute -right-20 -top-28 h-80 w-80 rounded-full bg-cyan-500/20 blur-3xl" />
        <div className="absolute -bottom-32 left-1/3 h-72 w-72 rounded-full bg-brand-500/20 blur-3xl" />
        <div className="relative grid gap-8 xl:grid-cols-[1.35fr_.65fr] xl:items-end">
          <div>
            <div className="mb-5 inline-flex items-center gap-2 rounded-full border border-white/15 bg-white/10 px-3 py-1.5 text-xs font-bold tracking-wide text-cyan-200">
              INTEGRATED FOOD SAFETY OPERATING SYSTEM
            </div>
            <h1 className="max-w-4xl text-3xl font-bold leading-tight md:text-4xl">
              Satu ekosistem FSMS. Setiap kontrol terhubung dari risiko sampai bukti efektivitas.
            </h1>
            <p className="mt-4 max-w-3xl text-sm leading-6 text-gray-300 md:text-base">
              Dirancang untuk operasi pangan yang membutuhkan kendali harian, audit readiness, traceability,
              dan continual improvement dalam satu sumber data.
            </p>
            <div className="mt-6 flex flex-wrap gap-3">
              <Link href="/haccp" className="rounded-xl bg-cyan-500 px-5 py-3 text-sm font-bold text-gray-950 transition hover:bg-cyan-400">
                Mulai dari HACCP
              </Link>
              <Link href="/monitoring" className="rounded-xl border border-white/20 bg-white/10 px-5 py-3 text-sm font-bold transition hover:bg-white/15">
                Buka live controls
              </Link>
            </div>
          </div>
          <div className="grid grid-cols-3 gap-3">
            {[["9", "Submodul"], ["1", "Data backbone"], ["360°", "Audit trail"]].map(([value, label]) => (
              <div key={label} className="rounded-2xl border border-white/10 bg-white/5 p-4 text-center backdrop-blur">
                <p className="text-2xl font-bold text-cyan-300">{value}</p>
                <p className="mt-1 text-[11px] text-gray-400">{label}</p>
              </div>
            ))}
          </div>
        </div>
      </section>

      <section className="mt-7">
        <div className="mb-5 flex flex-col justify-between gap-2 sm:flex-row sm:items-end">
          <div>
            <p className="text-xs font-bold uppercase tracking-[0.18em] text-brand-500">FSMS capability map</p>
            <h2 className="mt-1 text-2xl font-bold text-gray-900 dark:text-white">Submodul operasional</h2>
          </div>
          <p className="max-w-xl text-sm text-gray-500 dark:text-gray-400">
            Dipisah berdasarkan tanggung jawab proses, tetapi tetap berbagi batch, evidence, action, owner, dan audit trail.
          </p>
        </div>
        <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-3">
          {fsmsModules.map((module, index) => {
            const tones = accentClasses[module.accent];
            return (
              <Link key={module.slug} href={`/${module.slug}`} className={`${card} group relative overflow-hidden p-5 transition hover:-translate-y-0.5 hover:border-brand-300 hover:shadow-lg`}>
                <div className={`absolute inset-x-0 top-0 h-1 bg-gradient-to-r ${tones.split(" ").slice(0, 2).join(" ")}`} />
                <div className="flex items-start justify-between gap-4">
                  <span className={`flex h-10 w-10 items-center justify-center rounded-xl text-sm font-black ${tones.split(" ").slice(2).join(" ")}`}>
                    {String(index + 1).padStart(2, "0")}
                  </span>
                  <span className="rounded-full bg-gray-100 px-2.5 py-1 text-[10px] font-bold uppercase tracking-wide text-gray-500 dark:bg-gray-800 dark:text-gray-400">
                    {module.capability}
                  </span>
                </div>
                <h3 className="mt-4 text-lg font-bold text-gray-900 group-hover:text-brand-600 dark:text-white">{module.name}</h3>
                <p className="mt-2 min-h-12 text-sm leading-6 text-gray-500 dark:text-gray-400">{module.description}</p>
                <div className="mt-4 flex items-center justify-between border-t border-gray-100 pt-4 text-xs dark:border-gray-800">
                  <span className="text-gray-400">{module.workflow.length} workflow gates</span>
                  <span className="font-bold text-brand-600">Open module →</span>
                </div>
              </Link>
            );
          })}
        </div>
      </section>

      <section className={`${card} mt-7 overflow-hidden`}>
        <div className="grid lg:grid-cols-[.7fr_1.3fr]">
          <div className="bg-gradient-to-br from-brand-600 to-cyan-600 p-6 text-white md:p-8">
            <p className="text-xs font-bold uppercase tracking-[0.18em] text-cyan-100">Connected workflow</p>
            <h2 className="mt-3 text-2xl font-bold">Deviasi tidak berhenti sebagai catatan.</h2>
            <p className="mt-3 text-sm leading-6 text-cyan-50/90">
              Setiap kegagalan kontrol membawa konteks batch, produk, pemilik, dan evidence menuju keputusan berikutnya.
            </p>
          </div>
          <div className="p-6 md:p-8">
            <div className="flex min-w-max items-center gap-2 overflow-x-auto pb-2">
              {["Control fails", "Product hold", "NCR", "Root cause", "CAPA", "Effectiveness", "Release / close"].map((step, index, rows) => (
                <div key={step} className="flex items-center gap-2">
                  <div className="w-28 rounded-xl border border-gray-200 bg-gray-50 px-3 py-4 text-center dark:border-gray-700 dark:bg-gray-900">
                    <span className="block text-[10px] font-bold text-brand-500">{String(index + 1).padStart(2, "0")}</span>
                    <span className="mt-1 block text-xs font-semibold text-gray-800 dark:text-white/90">{step}</span>
                  </div>
                  {index < rows.length - 1 && <span className="text-brand-400">→</span>}
                </div>
              ))}
            </div>
          </div>
        </div>
      </section>
    </>
  );
}
