import { ApprovalsPage } from '@/features/approvals/approvals-page';

/** `?show=corrections` or `?show=overdue` opens that list (links from the dashboard). */
export default async function Page({ searchParams }: { searchParams: Promise<{ show?: string }> }) {
  const show = (await searchParams).show;
  return <ApprovalsPage show={show === 'corrections' || show === 'overdue' ? show : 'leave'} />;
}
