import { NavLink } from 'react-router-dom';
import { LayoutDashboard, Users, MessageSquareText, Settings, Bot, Database, Calendar, DollarSign } from 'lucide-react';


import { clsx } from 'clsx';
import { twMerge } from 'tailwind-merge';

function cx(...inputs) {
  return twMerge(clsx(inputs));
}

export function Sidebar() {
  const links = [
    { to: '/', icon: LayoutDashboard, label: 'Visão Geral' },
    { to: '/appointments', icon: Calendar, label: 'Agendamentos' },
    { to: '/finance', icon: DollarSign, label: 'Financeiro' },
    { to: '/leads', icon: Users, label: 'Mensagens' },

    { to: '/flows', icon: MessageSquareText, label: 'Fluxos & Respostas' },
    { to: '/database', icon: Database, label: 'Banco de Dados' },
    { to: '/settings', icon: Settings, label: 'Configurações do Bot' },
  ];


  return (
    <aside className="w-64 glass-panel border-r border-border h-screen sticky top-0 flex flex-col transition-all duration-300">
      <div className="p-6 flex items-center gap-3">
        <img src="/logo-full.png" alt="Whatabotz" className="h-10 w-auto drop-shadow-md" />
      </div>

      <nav className="flex-1 px-4 mt-6 space-y-2">
        {links.map((link) => (
          <NavLink
            key={link.to}
            to={link.to}
            className={({ isActive }) =>
              cx(
                "flex items-center gap-3 px-4 py-3 rounded-lg font-medium transition-all duration-200",
                isActive 
                  ? "bg-primary/10 text-primary border border-primary/20 shadow-[0_0_10px_rgba(16,185,129,0.05)]" 
                  : "text-textMuted hover:bg-white/5 hover:text-white"
              )
            }
          >
            <link.icon className="w-5 h-5" />
            {link.label}
          </NavLink>
        ))}
      </nav>

      <div className="p-6 text-xs text-textMuted text-center">
        Whatabotz Modular v1.0
      </div>
    </aside>
  );
}
