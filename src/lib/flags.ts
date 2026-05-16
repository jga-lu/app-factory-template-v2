// Lightweight feature-flag util. Use for any user-visible change with non-trivial scope.
// Add new flags below; default them to OFF; switch on per environment via VITE_FLAG_<NAME>.

type FlagName = 'exampleFlag';

const flagDefaults: Record<FlagName, boolean> = {
  exampleFlag: false,
};

function readEnvFlag(name: FlagName): boolean | null {
  const envKey = `VITE_FLAG_${name.replace(/([A-Z])/g, '_$1').toUpperCase()}`;
  // @ts-expect-error - Vite env injection
  const v = import.meta?.env?.[envKey];
  if (v === undefined) return null;
  return v === 'true' || v === '1' || v === true;
}

export function isFlagOn(name: FlagName): boolean {
  const fromEnv = readEnvFlag(name);
  if (fromEnv !== null) return fromEnv;
  return flagDefaults[name];
}

export const flags = {
  isOn: isFlagOn,
};
