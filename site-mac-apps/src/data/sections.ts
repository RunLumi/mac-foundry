// The other public sections of runlumi.app. Every footer and llms.txt link them.
// `/webgames` has no trailing slash: that is its canonical address.
export const SECTIONS = [
  { name: 'Browser games', url: 'https://runlumi.app/webgames' },
  { name: 'Mobile games', url: 'https://runlumi.app/games/' },
  { name: 'iPhone and Android apps', url: 'https://runlumi.app/apps/' },
  { name: 'Windows apps', url: 'https://runlumi.app/windows/' },
  { name: 'Developer tools', url: 'https://runlumi.app/dev-tools/' },
  { name: 'Agent skills', url: 'https://runlumi.app/skills/' },
] as const;
