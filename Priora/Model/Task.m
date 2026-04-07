//
//  Task.m
//  Priora
//
//  Created by Abdelrahman on 07/04/2026.
//

#import "Task.h"

@implementation Task

+ (BOOL)supportsSecureCoding {
    return YES;
}

- (instancetype)initWithTitle:(NSString *)title
                  description:(NSString *)description
                   priority:(TaskPriority)priority
                      dueDate:(NSDate *) date{
    self = [super init];
    if (self) {
        _taskID = [[NSUUID UUID] UUIDString];
        _createdAt = [NSDate date];
        _title = title;
        _taskDescription = description;
        _priority = priority;
        _status = TaskStatusToDo;
        _hasReminder = NO;
        _dueDate = date;
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:self.taskID forKey:@"taskID"];
    [coder encodeObject:self.title forKey:@"title"];
    [coder encodeObject:self.taskDescription forKey:@"taskDescription"];
    [coder encodeInteger:self.priority forKey:@"priority"];
    [coder encodeInteger:self.status forKey:@"status"];
    [coder encodeObject:self.dueDate forKey:@"dueDate"];
    [coder encodeBool:self.hasReminder forKey:@"hasReminder"];
    [coder encodeObject:self.createdAt forKey:@"createdAt"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super init];
    if (self) {
        _taskID = [coder decodeObjectOfClass:[NSString class] forKey:@"taskID"];
        _title = [coder decodeObjectOfClass:[NSString class] forKey:@"title"];
        _taskDescription = [coder decodeObjectOfClass:[NSString class] forKey:@"taskDescription"];
        _priority = [coder decodeIntegerForKey:@"priority"];
        _status = [coder decodeIntegerForKey:@"status"];
        _dueDate = [coder decodeObjectOfClass:[NSDate class] forKey:@"dueDate"];
        _hasReminder = [coder decodeBoolForKey:@"hasReminder"];
        _createdAt = [coder decodeObjectOfClass:[NSDate class] forKey:@"createdAt"];
    }
    return self;
}


- (NSString *)priorityString {
    switch (self.priority) {
        case TaskPriorityHigh:   return @"High";
        case TaskPriorityMedium: return @"Medium";
        case TaskPriorityLow:    return @"Low";
        default:                 return @"Unknown";
    }
}

- (NSString *)statusString {
    switch (self.status) {
        case TaskStatusToDo:       return @"To Do";
        case TaskStatusInProgress: return @"In Progress";
        case TaskStatusDone:       return @"Done";
        default:                   return @"Unknown";
    }
}
- (NSString *)dueDateString {
    if (!self.dueDate) {
        return @"No Date";
    }
    
    static NSDateFormatter *formatter = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        formatter = [[NSDateFormatter alloc] init];
        formatter.dateStyle = NSDateFormatterMediumStyle;
        formatter.timeStyle = NSDateFormatterShortStyle;
    });
    
    return [formatter stringFromDate:self.dueDate];
}
@end
