public with sharing class AgentLoginStreakController {
    @AuraEnabled(cacheable=true)
    public static List<AgentLoginStreakWrapper> getAgentsLoginStreak() {
        List<AgentLoginStreakWrapper> results = new List<AgentLoginStreakWrapper>();

        // Fetch Sales Agent users
        List<User> agents = [
            SELECT Id, Name
            FROM User
            WHERE Profile.Name = 'Sales Agent'
            LIMIT 100
        ];

        for (User agent : agents) {
            // Fetch login history for past 30 days
            List<LoginHistory> logins = [
                SELECT LoginTime, LoginType, SourceIp
                FROM LoginHistory
                WHERE UserId = :agent.Id
                AND LoginTime >= :Date.today().addDays(-30)
                ORDER BY LoginTime DESC
            ];

            // Set to track unique login dates (avoiding timezone bugs)
            Set<Date> loginDates = new Set<Date>();
            DateTime lastLoginTime = null;

            for (LoginHistory lh : logins) {
                loginDates.add(lh.LoginTime.dateGmt()); // use dateGmt() to avoid timezone issues
                if (lastLoginTime == null) {
                    lastLoginTime = lh.LoginTime;
                }
            }

            // Calculate streak starting from today
            Integer streak = 0;
            for (Integer i = 0; i < 30; i++) {
                Date day = Date.today().addDays(-i);
                if (loginDates.contains(day)) {
                    streak++;
                } else {
                    break; // break on first missed day
                }
            }

            // Estimate duration in minutes since last login
            Integer durationMinutes = 0;
            if (lastLoginTime != null) {
                durationMinutes = Integer.valueOf((DateTime.now().getTime() - lastLoginTime.getTime()) / (1000 * 60));
            }

            // Add result to wrapper list
            results.add(new AgentLoginStreakWrapper(
                agent.Id,
                agent.Name,
                streak,
                lastLoginTime,
                durationMinutes
            ));
        }

        return results;
    }

    // Wrapper class to send to LWC
    public class AgentLoginStreakWrapper {
        @AuraEnabled public Id agentId;
        @AuraEnabled public String agentName;
        @AuraEnabled public Integer loginStreak;
        @AuraEnabled public Datetime lastLoginTime;
        @AuraEnabled public Integer loginDurationMinutes;

        public AgentLoginStreakWrapper(Id agentId, String agentName, Integer loginStreak, Datetime lastLoginTime, Integer loginDurationMinutes) {
            this.agentId = agentId;
            this.agentName = agentName;
            this.loginStreak = loginStreak;
            this.lastLoginTime = lastLoginTime;
            this.loginDurationMinutes = loginDurationMinutes;
        }
    }
}