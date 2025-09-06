global class AgentScoreBatch implements Database.Batchable<SObject>, Schedulable {
    
    // 1. START: Query inquiries from last 30 days
    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
            SELECT Id, OwnerId, Status__c, CreatedDate, Flaged__c
            FROM Inquiry__c
            WHERE CreatedDate = LAST_N_DAYS:30
        ]);
    }
    
    // 2. EXECUTE: Process each batch scope
    global void execute(Database.BatchableContext bc, List<SObject> scope) {
        List<Inquiry__c> inquiries = (List<Inquiry__c>) scope;
        Map<Id, List<Inquiry__c>> inquiriesByAgent = new Map<Id, List<Inquiry__c>>();
        
        for (Inquiry__c inq : inquiries) {
            if (inq.OwnerId != null) {
                if (!inquiriesByAgent.containsKey(inq.OwnerId)) {
                    inquiriesByAgent.put(inq.OwnerId, new List<Inquiry__c>());
                }
                inquiriesByAgent.get(inq.OwnerId).add(inq);
            }
        }
        
        
        // Determine timeframe
        String timeFrameType = getTimeFrameType();
        Date today = Date.today();
        Date startDate = (timeFrameType == 'Weekly') 
            ? today.toStartOfWeek() 
            : Date.newInstance(today.year(), today.month(), 1);
        
        Set<String> keys = new Set<String>();
        for (Id agentId : inquiriesByAgent.keySet()) {
            keys.add(agentId + '-' + startDate.format());
        }
        
        Map<String, Agent_Score__c> existingScores = new Map<String, Agent_Score__c>();
        for (Agent_Score__c sc : [
            SELECT Agent_Month_Key__c, Total_Score__c, Flagged_Inquiry_Count__c,
            Inquries_Closed_Count__c, Avg_Response_Time__c, Number_of_Inquiry_Assigned__c,
            Weekend_Logins__c, Login_Streak__c, Activity_Score__c,
            Notes_Quality_Score__c, Consistency_Score__c, Speed_Score__c,
            Time_Frame__c, Time_Frame_Type__c, Agent__c
            FROM Agent_Score__c
            WHERE Agent_Month_Key__c IN :keys
        ]) {
            existingScores.put(sc.Agent_Month_Key__c, sc);
        }
        
        List<Agent_Score__c> toUpsert = new List<Agent_Score__c>();
        
        for (Id agentId : inquiriesByAgent.keySet()) {
            List<Inquiry__c> agentInqs = inquiriesByAgent.get(agentId);
            Integer totalScore = 0, flaggedCount = 0, closedCount = 0;
            Integer totalResponseSecs = 0, respondedCount = 0;
            Integer notesScoreTotal = 0, consistentCount = 0, activityScore = 0;
            
            for (Inquiry__c inq : agentInqs) {
                List<Task> tasks = [
                    SELECT CreatedDate, Description
                    FROM Task
                    WHERE WhatId = :inq.Id
                    ORDER BY CreatedDate ASC
                ];
                
                if (!tasks.isEmpty()) {
                    DateTime firstResponse = tasks[0].CreatedDate;
                    Long diffSeconds = (firstResponse.getTime() - inq.CreatedDate.getTime()) / 1000;
                    totalResponseSecs += (Integer) diffSeconds;
                    respondedCount++;
                    consistentCount++;
                    
                    if (diffSeconds <= 3600) totalScore += 10;
                    else if (diffSeconds <= 14400) totalScore += 5;
                    
                    for (Task t : tasks) {
                        if (!String.isBlank(t.Description)) {
                            Integer quality = 0;
                            Integer len = t.Description.length();
                            if (len > 100) quality += 2;
                            if (t.Description.containsIgnoreCase('client')) quality++;
                            if (t.Description.containsIgnoreCase('budget')) quality++;
                            if (t.Description.containsIgnoreCase('requirement')) quality++;
                            notesScoreTotal += quality;
                        }
                    }
                    
                    activityScore += tasks.size();
                }
                
                if (inq.Status__c != 'New Lead') {
                    Long minsElapsed = (DateTime.now().getTime() - inq.CreatedDate.getTime()) / (1000 * 60);
                    if (minsElapsed <= 360) totalScore += 5;
                    else if (minsElapsed <= 1440) totalScore += 2;
                }
                
                if (inq.Flaged__c == true) {
                    flaggedCount++;
                    totalScore -= 5;
                }
                
                
                if ('Won'.equals(inq.Status__c)) {
                    closedCount++;
                    totalScore += 3;
                }
            }
            
            Integer weekendLogins = getWeekendLogins(agentId, startDate);
            Integer loginStreak = getLoginStreak(agentId);
            
            Decimal avgResponseSec = (respondedCount > 0)
                ? (Decimal) totalResponseSecs / respondedCount 
                : 0;
            Decimal consistencyScore = (agentInqs.size() > 0)
                ? ((Decimal) consistentCount / agentInqs.size()) * 10
                : 0;
            Decimal notesQuality = (respondedCount > 0)
                ? (Decimal) notesScoreTotal / respondedCount
                : 0;
            
            Decimal speedScore = (avgResponseSec > 0 && avgResponseSec <= 3600) ? 10
                : (avgResponseSec <= 14400) ? 5 : 0;
            String avgResponseFormatted = (respondedCount > 0) ? formatTime(totalResponseSecs / respondedCount) : '00:00:00';
            String key = agentId + '-' + startDate.format();
            
            Agent_Score__c rec = existingScores.containsKey(key)
                ? existingScores.get(key)
                : new Agent_Score__c(
                    Agent__c = agentId,
                    Time_Frame__c = startDate,
                    Time_Frame_Type__c = timeFrameType,
                    Agent_Month_Key__c = key
                );
            
            rec.Total_Score__c = totalScore;
            rec.Flagged_Inquiry_Count__c = flaggedCount;
            rec.Inquries_Closed_Count__c = closedCount;
            rec.Avg_Response_Time__c = avgResponseFormatted;
            rec.Number_of_Inquiry_Assigned__c = agentInqs.size();
            rec.Weekend_Logins__c = weekendLogins;
            rec.Login_Streak__c = loginStreak;
            rec.Activity_Score__c = activityScore;
            rec.Notes_Quality_Score__c = notesQuality;
            rec.Consistency_Score__c = consistencyScore;
            rec.Speed_Score__c = speedScore;
            
            toUpsert.add(rec);
        }
        
        if (!toUpsert.isEmpty()) {
            upsert toUpsert Agent_Month_Key__c;
        }
    }
    
    // 3. FINISH: Optional post-processing
    global void finish(Database.BatchableContext bc) {
        // Implement logging or chaining if needed
    }
    
    // Schedulable execution entry point
    global void execute(SchedulableContext sc) {
        Database.executeBatch(this, 200);
    }
    
    // Helper: format seconds into HH:MM:SS
    public static String formatTime(Integer totalSeconds) {
        Integer h = totalSeconds / 3600;
        Integer m = Math.mod(totalSeconds, 3600) / 60;
        Integer s = Math.mod(totalSeconds, 60);
        return (h < 10 ? '0' : '') + h + ':' +
            (m < 10 ? '0' : '') + m + ':' +
            (s < 10 ? '0' : '') + s;
    }
    
    // Helper: count distinct weekend login days
    private static Integer getWeekendLogins(Id agentId, Date startDate) {
        Set<Date> weekendDays = new Set<Date>();
        for (LoginHistory lh : [
            SELECT LoginTime
            FROM LoginHistory
            WHERE UserId = :agentId AND LoginTime >= :startDate
        ]) {
            Integer dayOfWeek = Integer.valueOf(lh.LoginTime.format('u'));
            if (dayOfWeek == 6 || dayOfWeek == 7) {
                weekendDays.add(lh.LoginTime.date());
            }
        }
        return weekendDays.size();
    }
    
    // Helper: compute login streak
    private static Integer getLoginStreak(Id agentId) {
        Set<Date> dates = new Set<Date>();
        for (LoginHistory lh : [
            SELECT LoginTime
            FROM LoginHistory
            WHERE UserId = :agentId AND LoginTime >= :Date.today().addDays(-30)
            ORDER BY LoginTime DESC
        ]) {
            dates.add(lh.LoginTime.date());
        }
        
        Integer streak = 0;
        for (Integer i = 0; i < 30; i++) {
            Date dt = Date.today().addDays(-i);
            if (dates.contains(dt)) {
                streak++;
            } else {
                break;
            }
        }
        return streak;
    }
    
    // Helper: get time frame from custom metadata config
    private static String getTimeFrameType() {
        return [SELECT Time_Frame_Type__c FROM Agent_Scores__mdt LIMIT 1].Time_Frame_Type__c;
    }
}