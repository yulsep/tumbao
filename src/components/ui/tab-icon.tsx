import Svg, { Circle, Path, Rect } from 'react-native-svg';

export type TabIconName = 'agenda' | 'courses' | 'venues' | 'my-plans';

type TabIconProps = {
  name: TabIconName;
  color: string;
  size?: number;
};

// Line icons for the bottom tabs, drawn on a 24x24 grid.
export function TabIcon({ name, color, size = 22 }: TabIconProps) {
  return (
    <Svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke={color}
      strokeWidth={1.7}
      strokeLinecap="round"
      strokeLinejoin="round">
      {name === 'agenda' && (
        <>
          <Rect x={3} y={5} width={18} height={16} rx={2} />
          <Path d="M3 10h18M8 3v4M16 3v4" />
        </>
      )}
      {name === 'courses' && (
        <>
          <Path d="M2 9l10-5 10 5-10 5z" />
          <Path d="M6 11v5c3 2.5 9 2.5 12 0v-5" />
        </>
      )}
      {name === 'venues' && (
        <>
          <Path d="M12 21s7-6.2 7-11.5A7 7 0 005 9.5C5 14.8 12 21 12 21z" />
          <Circle cx={12} cy={9.5} r={2.5} />
        </>
      )}
      {name === 'my-plans' && <Path d="M6 3h12v18l-6-4.5L6 21z" />}
    </Svg>
  );
}
