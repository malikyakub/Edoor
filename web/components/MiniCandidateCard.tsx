import React from 'react';
import Image from 'next/image';
import { GraduationCap } from 'lucide-react';

interface MiniCandidateCardProps {
  name: string;
  faculty?: string;
  imageUrl: string;
}

const MiniCandidateCard: React.FC<MiniCandidateCardProps> = ({ name, faculty, imageUrl }) => {
  return (
    <div className="flex items-center gap-4 p-2 rounded-lg hover:bg-gray-100 dark:hover:bg-gray-800 transition-colors">
      <div className="relative w-12 h-12 rounded-full overflow-hidden">
        <Image
          src={imageUrl}
          alt={name}
          fill
          className="object-cover"
        />
      </div>
      <div>
        <h4 className="font-bold text-gray-900 dark:text-white">{name}</h4>
        {faculty && (
          <div className="flex items-center gap-1 text-sm text-gray-500 dark:text-gray-400">
            <GraduationCap className="w-3 h-3" />
            <span>{faculty}</span>
          </div>
        )}
      </div>
    </div>
  );
};

export default MiniCandidateCard;
