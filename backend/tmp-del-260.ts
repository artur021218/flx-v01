import { PrismaClient } from '@prisma/client';

async function main() {
  const p = new PrismaClient();
  const r = await p.user.deleteMany({
    where: { email: { in: ['b260-http-check@test.flylang.dev'] } },
  });
  console.log('DELETED=' + JSON.stringify(r));
  await p.$disconnect();
}

main().catch((e) => {
  console.error('ERR', (e as Error).message);
  process.exit(1);
});