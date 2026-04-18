import React, { useEffect, useState, useRef } from 'react';
import { Volume2, VolumeX, Bell, MessageSquare } from 'lucide-react';
import { API_URL } from '../api';

const SOUNDS = {
  NEW_LEAD: 'https://cdn.pixabay.com/audio/2022/03/10/audio_c3507855b3.mp3', // Ping discreto
  HUMAN_REQUEST: 'https://cdn.pixabay.com/audio/2021/08/04/audio_0625c1539c.mp3', // Sino chamativo
  HUMAN_MESSAGE: 'https://cdn.pixabay.com/audio/2021/08/04/audio_0625c1539c.mp3', // Mesmo sino para recados
  NEW_APPOINTMENT: 'https://cdn.pixabay.com/audio/2021/08/04/audio_bbdec396d1.mp3' // Chime sucessful
};

export default function SoundNotification() {
  const [isEnabled, setIsEnabled] = useState(false);
  const [lastEvent, setLastEvent] = useState(null);
  const eventSourceRef = useRef(null);

  useEffect(() => {
    // Pegamos a API Key do localStorage (usada pelo fetchWithAuth)
    const apiKey = localStorage.getItem('admin_api_key');
    if (!apiKey) return;

    const url = new URL(`${API_URL}/api/events/stream`);
    url.searchParams.append('api_key', apiKey);
    
    const es = new EventSource(url.toString());
    eventSourceRef.current = es;

    es.onmessage = (event) => {
      try {
        const data = JSON.parse(event.data);
        handleEvent(data);
      } catch (err) {
        console.error('[SSE] Error parsing event:', err);
      }
    };

    es.onerror = (err) => {
      console.error('[SSE] Connection error:', err);
      es.close();
    };

    return () => {
      if (es) es.close();
    };
  }, []);

  const handleEvent = (event) => {
    console.log('[EVENT RECEIVED]', event);
    
    if (['NEW_LEAD', 'HUMAN_REQUEST', 'HUMAN_MESSAGE', 'NEW_APPOINTMENT'].includes(event.type)) {
      setLastEvent(event);
      if (isEnabled) {
        playSound(event.type);
      }
      
      // Auto-limpa a notificação visual após 10 segundos
      setTimeout(() => setLastEvent(null), 10000);
    }
  };

  const playSound = (type) => {
    const audioUrl = SOUNDS[type];
    if (audioUrl) {
      const audio = new Audio(audioUrl);
      audio.play().catch(err => console.warn('[AUDIO] Playback blocked by browser:', err));
    }
  };

  return (
    <>
      <div className="fixed bottom-6 right-6 z-[100] flex items-center gap-2">
        <button
          onClick={() => setIsEnabled(!isEnabled)}
          className={`flex items-center gap-2 px-3 py-1.5 rounded-full border transition-all shadow-lg ${
            isEnabled 
              ? 'bg-primary/20 border-primary/50 text-primary' 
              : 'bg-white/5 border-white/10 text-textMuted'
          }`}
          title={isEnabled ? 'Som Ativado' : 'Som Desativado'}
        >
          {isEnabled ? <Volume2 className="w-4 h-4" /> : <VolumeX className="w-4 h-4" />}
          <span className="text-[10px] font-bold uppercase tracking-wider">
            {isEnabled ? 'Som ON' : 'Som OFF'}
          </span>
        </button>
      </div>

      {lastEvent && (
        <div className="fixed bottom-6 right-6 z-[100] animate-in slide-in-from-right-10 duration-500">
          <div className={`p-4 rounded-2xl border shadow-2xl flex items-center gap-4 min-w-[320px] ${
            lastEvent.type === 'HUMAN_REQUEST' 
              ? 'bg-red-500/20 border-red-500/40 text-red-100' 
              : lastEvent.type === 'NEW_APPOINTMENT'
              ? 'bg-yellow-500/20 border-yellow-500/40 text-yellow-100'
              : 'bg-emerald-500/20 border-emerald-500/40 text-emerald-100'
          } backdrop-blur-md`}>
            <div className={`p-3 rounded-xl ${
              lastEvent.type === 'HUMAN_REQUEST' ? 'bg-red-500/30' : 
              lastEvent.type === 'NEW_APPOINTMENT' ? 'bg-yellow-500/30' : 'bg-emerald-500/30'
            }`}>
              {lastEvent.type === 'HUMAN_REQUEST' ? <Bell className="w-6 h-6" /> : 
               lastEvent.type === 'NEW_APPOINTMENT' ? <Calendar className="w-6 h-6" /> : <MessageSquare className="w-6 h-6" />}
            </div>
            <div>
              <div className="text-xs font-bold uppercase tracking-widest opacity-70 mb-1">
                {lastEvent.type === 'HUMAN_REQUEST' ? 'Atendente Humano 🔥' : 
                 lastEvent.type === 'HUMAN_MESSAGE' ? 'Novo Recado Recebido! 📝' :
                 lastEvent.type === 'NEW_APPOINTMENT' ? 'Novo Agendamento! ✂️' : 'Novo Lead Captado 🚀'}
              </div>
              <div className="font-bold text-lg">{lastEvent.data.nome || lastEvent.data.cliente || 'Cliente Anônimo'}</div>
              <div className="text-sm opacity-80">
                {lastEvent.type === 'NEW_APPOINTMENT' ? `${lastEvent.data.servico} - ${lastEvent.data.hora}` : 
                 lastEvent.type === 'HUMAN_MESSAGE' ? lastEvent.data.recado : lastEvent.data.telefone}
              </div>
            </div>
            <button onClick={() => setLastEvent(null)} className="ml-auto p-1 hover:bg-white/10 rounded-lg">
               <span className="text-xl">&times;</span>
            </button>
          </div>
        </div>
      )}
    </>
  );
}

