import React from 'react';

interface CustomCalendarIconProps {
  date: Date;
}

const CustomCalendarIcon: React.FC<CustomCalendarIconProps> = ({ date }) => {
  const month = date.toLocaleDateString('en-US', { month: 'short' });
  const day = date.getDate();

  return (
    <div className="flex flex-col items-center justify-center w-10 h-10 rounded-lg bg-white/20">
      <div className="w-full text-center text-black bg-white rounded-t-lg text-xs font-bold">
        {month.toUpperCase()}
      </div>
      <div className="grow flex items-center justify-center text-lg font-bold text-white">
        {day}
      </div>
    </div>
  );
};

export default CustomCalendarIcon;
