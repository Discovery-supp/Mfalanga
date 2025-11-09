import { Send, Download, Upload, Users } from 'lucide-react';
import { useLanguage } from '../contexts/LanguageContext';

interface QuickActionsProps {
  onAction: (action: 'send' | 'receive' | 'deposit' | 'agents') => void;
}

export const QuickActions = ({ onAction }: QuickActionsProps) => {
  const { t } = useLanguage();

  const actions = [
    { id: 'send' as const, icon: Send, label: t('send'), color: 'bg-blue-500' },
    { id: 'receive' as const, icon: Download, label: t('receive'), color: 'bg-green-500' },
    { id: 'deposit' as const, icon: Upload, label: t('deposit'), color: 'bg-orange-500' },
    { id: 'agents' as const, icon: Users, label: t('agents'), color: 'bg-purple-500' },
  ];

  return (
    <div className="grid grid-cols-4 gap-4">
      {actions.map((action) => {
        const Icon = action.icon;
        return (
          <button
            key={action.id}
            onClick={() => onAction(action.id)}
            className="flex flex-col items-center gap-2 p-4 bg-white dark:bg-gray-800 rounded-xl shadow-md hover:shadow-lg transition group"
          >
            <div className={`${action.color} p-3 rounded-full group-hover:scale-110 transition`}>
              <Icon size={24} className="text-white" />
            </div>
            <span className="text-xs font-medium text-gray-700 dark:text-gray-300">
              {action.label}
            </span>
          </button>
        );
      })}
    </div>
  );
};
