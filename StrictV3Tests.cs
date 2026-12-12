using System;
internal static class StrictTests {
    static void Expect(int delta, long time, bool blocked) {
        var r = ScrollRevive.ProcessForTests(delta, time);
        if (r.Blocked != blocked) throw new Exception("Unexpected result at " + time + ": " + r.Outcome);
    }
    static int Main() {
        ScrollRevive.ResetForTests(false, 250);
        Expect(120, 100, true);
        Expect(120, 120, true);
        Expect(120, 140, false);
        // Actual fault: three opposite ticks spanning 8 ms after pause.
        Expect(-120, 467, true);
        Expect(-120, 473, true);
        Expect(-120, 475, true);
        Expect(120, 499, false);
        Expect(120, 531, false);
        // Isolated reversal, then return to established direction.
        Expect(-120, 900, true);
        Expect(120, 920, false);
        // Real reversal after pause, spanning at least 35 ms.
        Expect(-120, 1200, true);
        Expect(-120, 1220, true);
        Expect(-120, 1240, false);
        // Recovery within lock: five opposite ticks spanning 90 ms.
        Expect(120, 1250, true);
        Expect(120, 1275, true);
        Expect(120, 1300, true);
        Expect(120, 1325, true);
        Expect(120, 1340, false);
        // A stale candidate cannot contribute to confirmation.
        Expect(-120, 1700, true);
        Expect(-120, 1860, true);
        Expect(-120, 1880, true);
        Expect(-120, 1900, false);
        ScrollRevive.ResetForTests(true, 250);
        Expect(-120, 100, false);
        Expect(120, 108, true);
        Expect(120, 124, false);
        Console.WriteLine("Strict V3 and original adaptive tests passed.");
        return 0;
    }
}
