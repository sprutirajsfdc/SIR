@RestResource(urlMapping='/scaurasync/v/projects')
global without sharing class ScauraInventoryAPI {

    @HttpGet
    global static void doGet() {
        RestResponse res = RestContext.response;

        List<String> parts = new List<String>();
        parts.add('<?xml version="1.0" encoding="UTF-8"?>');
        parts.add('<Projects>');

        // Get Project fields
        Schema.FieldSet projFieldSet = Project__c.SObjectType.getDescribe().fieldSets.getMap().get('Scaura_Fields');
        Set<String> projFieldNames = new Set<String>();
        for (Schema.FieldSetMember f : projFieldSet.getFields()) {
            projFieldNames.add(f.getFieldPath());
        }
        projFieldNames.add('Id');

        // Get Unit fields
        Schema.FieldSet unitFieldSet = Unit__c.SObjectType.getDescribe().fieldSets.getMap().get('Scaura_Fields');
        Set<String> unitFieldNames = new Set<String>();
        for (Schema.FieldSetMember f : unitFieldSet.getFields()) {
            unitFieldNames.add(f.getFieldPath());
        }
        unitFieldNames.add('Id');
        unitFieldNames.add('Project__c');

        // Query all Projects
        String projQuery = 'SELECT ' + String.join(new List<String>(projFieldNames), ',') +
                           ' FROM Project__c WHERE Offboarded__c = FALSE AND CurrencyIsoCode = \'SAR\'';
        List<Project__c> projects = Database.query(projQuery);

        // Query all Units in one go
        String unitQuery = 'SELECT ' + String.join(new List<String>(unitFieldNames), ',') +
                           ' FROM Unit__c WHERE Offboarded__c = FALSE AND CurrencyIsoCode = \'SAR\' ' +
                           ' AND Project__c IN :projects';
        List<Unit__c> units = Database.query(unitQuery);

        // Group units by Project__c
        Map<Id, List<Unit__c>> unitsByProject = new Map<Id, List<Unit__c>>();
        for (Unit__c u : units) {
            if (!unitsByProject.containsKey(u.Project__c)) {
                unitsByProject.put(u.Project__c, new List<Unit__c>());
            }
            unitsByProject.get(u.Project__c).add(u);
        }

        // Add totals
        parts.add('<TotalProjectCount>' + projects.size() + '</TotalProjectCount>');
        parts.add('<TotalUnitCount>' + units.size() + '</TotalUnitCount>');

        // Loop Projects
        for (Project__c proj : projects) {
            parts.add('<Project>');
            for (Schema.FieldSetMember f : projFieldSet.getFields()) {
                Object val = proj.get(f.getFieldPath());
                if (val != null) {
                    parts.add('<' + f.getFieldPath() + '>' +
                              escapeXml(String.valueOf(val)) +
                              '</' + f.getFieldPath() + '>');
                }
            }

            parts.add('<Units>');
            if (unitsByProject.containsKey(proj.Id)) {
                for (Unit__c unit : unitsByProject.get(proj.Id)) {
                    parts.add('<Unit>');
                    for (Schema.FieldSetMember uf : unitFieldSet.getFields()) {
                        Object val = unit.get(uf.getFieldPath());
                        if (val != null) {
                            parts.add('<' + uf.getFieldPath() + '>' +
                                      escapeXml(String.valueOf(val)) +
                                      '</' + uf.getFieldPath() + '>');
                        }
                    }
                    parts.add('</Unit>');
                }
            }
            parts.add('</Units>');
            parts.add('</Project>');
        }

        parts.add('</Projects>');

        String xmlOutput = String.join(parts, '');

        res.statusCode = 200;
        res.addHeader('Content-Type', 'application/xml');
        res.responseBody = Blob.valueOf(xmlOutput);
    }

    private static String escapeXml(String input) {
        if (input == null) return '';
        return input.replace('&', '&amp;')
                    .replace('<', '&lt;')
                    .replace('>', '&gt;')
                    .replace('"', '&quot;')
                    .replace('\'', '&apos;');
    }
}